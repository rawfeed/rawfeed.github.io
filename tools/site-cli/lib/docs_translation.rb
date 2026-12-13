# frozen_string_literal: true

require "date"
require "fileutils"
require "open3"
require "optparse"
require "tmpdir"
require "tempfile"
require_relative "site_docs"
require_relative "agent_models"

module DocsTranslation
  EFFORTS = %w[low medium high].freeze
  SKILL = File.join(SiteDocs::ROOT, "tools/skills/docs-translation/SKILL.md")
  FRONT_MATTER = /\A---[ \t]*\r?\n(.*?)^---[ \t]*\r?\n/m
  FENCES = /^ {0,3}(`{3,}|~{3,})[^\n]*\n.*?^ {0,3}\1[ 	]*$/m
  LITERALS = /\]\(<?([^[:space:])>]+)|(`+[^`]*`+)|(\{\{.*?\}\}|\{%.*?%\})/

  module_function

  def run(args)
    options = {}
    parser = OptionParser.new do |cli|
      cli.banner = "Usage: bundle exec rawfeed posts:translate -a AGENT -p PROJECT"
      cli.on("-a", "--agent AGENT", AgentModels::AGENTS) { |value| options[:agent] = value }
      cli.on("-p", "--project PROJECT") { |value| options[:project] = value }
      cli.on("-m", "--model MODEL", "Model passed to the selected agent") { |value| options[:model] = value }
      cli.on("-e", "--effort LEVEL", EFFORTS, "low, medium, or high (Codex and Claude only)") do |value|
        options[:effort] = value
      end
      cli.on("--force") { options[:force] = true }
      cli.on("-h", "--help") { puts cli; return }
    end
    parser.parse!(args)
    abort parser.to_s unless args.empty? && options[:agent] && options[:project]

    agent = options.fetch(:agent)
    abort "--effort is supported only by Codex and Claude." if agent == "opencode" && options[:effort]

    project = options.fetch(:project)
    config = YAML.safe_load_file(File.join(SiteDocs::ROOT, "_config.yml"))
    doc = config.fetch("remote_docs").find { |entry| entry["id"] == project }
    abort "Unknown documentation project: #{project}" unless doc
    override = ENV[doc["env"]].to_s
    source = File.expand_path(override.empty? ? File.join("_remote", project, doc.fetch("path", "docs")) : override, SiteDocs::ROOT)
    files = Dir.glob("**/*.md", base: source).sort
    abort "Documentation missing. Run bundle exec rawfeed doc --#{project} first." if files.empty?

    destination = File.join(SiteDocs::ROOT, "docs", "pt-br", project)
    files.each do |relative|
      target = File.join(destination, relative)
      next if File.exist?(target) && !options[:force]

      original = File.read(File.join(source, relative), encoding: "UTF-8")
      translated = translate(agent, original, model: options[:model], effort: options[:effort])
      unless protected_text(original) == protected_text(translated) && same_metadata?(original, translated)
        abort "Translation changed metadata, code, Liquid or links: #{relative}"
      end

      FileUtils.mkdir_p(File.dirname(target))
      Tempfile.create(["translation-", ".md"], File.dirname(target)) do |file|
        file.write(translated)
        file.close
        File.rename(file.path, target)
      end
      puts "Translated #{project}/#{relative}"
    end
  rescue OptionParser::ParseError, Psych::Exception, SystemCallError => e
    abort e.message
  end

  def same_metadata?(original, translated)
    source, target = [original, translated].map { |markdown| markdown[FRONT_MATTER, 1] }
    return source.nil? && target.nil? if source.nil? || target.nil?

    before, after = [source, target].map { |yaml| YAML.safe_load(yaml, permitted_classes: [Date, Time]) }
    return false unless before.is_a?(Hash) && after.is_a?(Hash) && before.keys.sort == after.keys.sort

    before.all? do |key, value|
      if %w[title description subtitle].include?(key) && value.is_a?(String)
        after[key].is_a?(String)
      else
        value == after[key]
      end
    end
  end

  def protected_text(markdown)
    blocks = []
    body = markdown.gsub(FENCES) { |block| blocks << block; "" }
    [blocks, body.scan(LITERALS).flatten.compact]
  end

  def translate(agent, source, model: nil, effort: nil)
    prompt = "#{File.read(SKILL)}\n\nSource Markdown follows:\n\n#{source}"
    Dir.mktmpdir("rawfeed-translation-") do |dir|
      answer = File.join(dir, "answer.md")
      request = File.join(dir, "request.md")
      stdin = prompt
      argv = case agent
             when "codex"
               %W[codex exec --sandbox read-only --skip-git-repo-check --ephemeral --output-last-message #{answer}]
             when "claude"
               ["claude", "-p", "--output-format", "text", "--no-session-persistence", "--tools", "", "--disallowedTools", "mcp__*"]
             when "opencode"
               File.write(request, prompt)
               stdin = ""
               ["opencode", "run", "--agent", "plan", "--file", request]
             end
      argv.concat(["--model", model]) if model
      if agent == "codex"
        argv.concat(["-c", "model_reasoning_effort=\"#{effort}\""]) if effort
        argv << "-"
      elsif agent == "claude"
        argv.concat(["--effort", effort]) if effort
      else
        argv << "Translate the supplied Markdown."
      end
      out, err, status = Open3.capture3(*argv, stdin_data: stdin, chdir: dir)
      abort "#{agent} failed (#{status.exitstatus}): #{err.lines.last(4).join.strip}" unless status.success?
      out = File.read(answer) if File.file?(answer)
      result = out.match(/^<<<RAWFEED_TRANSLATION\r?\n(.+?)^RAWFEED_TRANSLATION>>>[ \t]*\r?$/m)
      abort "#{agent} did not return marked Markdown." unless result && !result[1].strip.empty?
      result[1]
    end
  end
end
