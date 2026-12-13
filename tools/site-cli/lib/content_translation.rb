# frozen_string_literal: true

require "date"
require "fileutils"
require "open3"
require "optparse"
require "tmpdir"
require "tempfile"
require_relative "site_docs"
require_relative "agent_models"

module ContentTranslation
  EFFORTS = %w[low medium high].freeze
  SKILL = File.join(SiteDocs::ROOT, "tools/skills/docs-translation/SKILL.md")
  FRONT_MATTER = /\A---[ \t]*\r?\n(.*?)^---[ \t]*\r?\n/m
  FENCES = /^ {0,3}(`{3,}|~{3,})[^\n]*\n.*?^ {0,3}\1[ 	]*$/m
  LITERALS = /\]\(<?[^[:space:])>]+|`+[^`]*`+|\{\{(?:<.*?>|%.*?%|.*?)\}\}|\{%.*?%\}/
  PROTECTED = Regexp.union(FENCES, LITERALS)
  class InvalidTranslation < StandardError; end

  module_function

  def run(command, args)
    docs = command == "docs:translate"
    options = {}
    parser = OptionParser.new do |cli|
      cli.banner = "Usage: bundle exec rawfeed #{command} -a AGENT#{' -p PROJECT' if docs}"
      cli.on("-a", "--agent AGENT", AgentModels::AGENTS) { |value| options[:agent] = value }
      cli.on("-p", "--project PROJECT") { |value| options[:project] = value } if docs
      cli.on("-m", "--model MODEL", "Model passed to the selected agent") { |value| options[:model] = value }
      cli.on("-e", "--effort LEVEL", EFFORTS, "low, medium, or high (Codex and Claude only)") do |value|
        options[:effort] = value
      end
      cli.on("--force") { options[:force] = true }
      cli.on("-h", "--help") { puts cli; return }
    end
    parser.parse!(args)
    abort parser.to_s unless args.empty? && options[:agent] && (!docs || options[:project])

    agent = options.fetch(:agent)
    abort "--effort is supported only by Codex and Claude." if agent == "opencode" && options[:effort]

    source, destination, files = docs ? docs_paths(options.fetch(:project)) : posts_paths
    instructions = File.read(SKILL)
    unless docs
      instructions += "\nPreserve the front matter of the blog post. Keep its date, tags, and layout."
    end

    post_site = nil
    skipped = 0
    written = 0
    failures = []
    files.each do |relative|
      target = File.join(destination, relative)
      if File.exist?(target) && !options[:force]
        skipped += 1
        next
      end

      original = File.read(File.join(source, relative), encoding: "UTF-8")
      begin
        translated = translate_document(agent, original, instructions: instructions, model: options[:model], effort: options[:effort])
      rescue InvalidTranslation => e
        failures << relative
        warn "#{relative}: #{e.message}"
        next
      end

      unless docs
        post_site ||= load_post_site
        translated = localize_post(translated, File.join(source, relative), post_site)
      end
      FileUtils.mkdir_p(File.dirname(target))
      Tempfile.create(["translation-", ".md"], File.dirname(target)) do |file|
        file.write(translated)
        file.close
        File.rename(file.path, target)
      end
      puts "Translated #{target.delete_prefix("#{SiteDocs::ROOT}/")}"
      written += 1
    end
    puts "Translations: #{written} written, #{skipped} existing files skipped, #{failures.size} failed."
    abort "Failed files: #{failures.join(', ')}" unless failures.empty?
  rescue OptionParser::ParseError, Psych::Exception, SystemCallError => e
    abort e.message
  end

  def docs_paths(project)
    config = YAML.safe_load_file(File.join(SiteDocs::ROOT, "_config.yml"))
    doc = config.fetch("remote_docs").find { |entry| entry["id"] == project }
    abort "Unknown documentation project: #{project}" unless doc
    override = ENV[doc["env"]].to_s
    source = File.expand_path(override.empty? ? File.join("_remote", project, doc.fetch("path", "docs")) : override, SiteDocs::ROOT)
    files = Dir.glob("**/*.md", base: source).sort
    abort "Documentation missing. Run bundle exec rawfeed doc --#{project} first." if files.empty?

    destination = File.join(SiteDocs::ROOT, "docs", "pt-br", project)
    [source, destination, files]
  end

  def posts_paths
    source = File.join(SiteDocs::ROOT, "_posts")
    files = Dir.glob("*.{md,markdown}", base: source).sort
    abort "No source posts found in _posts/." if files.empty?

    [source, File.join(source, "pt-br"), files]
  end

  def load_post_site
    require "jekyll"
    config = Jekyll.configuration("source" => SiteDocs::ROOT, "config" => File.join(SiteDocs::ROOT, "_config.yml"))
    Jekyll::Site.new(config)
  end

  def localize_post(markdown, source_path, site)
    post = Jekyll::Document.new(source_path, site: site, collection: site.posts)
    post.read
    match = markdown.match(FRONT_MATTER)
    abort "Post front matter is missing: #{source_path}" unless match

    metadata = YAML.safe_load(match[1], permitted_classes: [Date, Time])
    metadata["lang"] = "pt-BR"
    metadata["permalink"] = "/pt-br#{post.url}"
    "#{YAML.dump(metadata)}---\n#{match.post_match}"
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

  def translate_document(agent, original, instructions:, **options)
    prefix = "RAWFEED_LITERAL_"
    prefix += "_" while original.include?(prefix)
    literals = {}
    masked = original.gsub(PROTECTED) do |literal|
      token = "#{prefix}#{literals.size}_END"
      literals[token] = literal
      token
    end
    instructions += "\nCopy every #{prefix}…_END placeholder verbatim, once and in the original order. Use a standalone line for a placeholder that occupies its own line."
    translated = translate(agent, masked, instructions: instructions, **options)
    tokens = /#{Regexp.escape(prefix)}\d+_END/
    unless translated.scan(tokens) == literals.keys
      raise InvalidTranslation, "Agent changed, dropped or reordered protected placeholders."
    end
    translated = translated.gsub(tokens, literals)
    unless protected_text(original) == protected_text(translated) && same_metadata?(original, translated)
      raise InvalidTranslation, "Translation changed metadata, code, templates or links."
    end
    translated
  end

  def translate(agent, source, instructions:, model: nil, effort: nil)
    prompt = "#{instructions}\n\nSource Markdown follows:\n\n#{source}"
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
      unless status.success?
        details = err.strip.empty? ? out : err
        abort "#{agent} failed (exit #{status.exitstatus || status.termsig}): #{details.lines.last(4).join.strip}"
      end
      out = File.read(answer) if File.file?(answer)
      result = out.match(/^<<<RAWFEED_TRANSLATION[ \t]*\r?\n(.+?)^RAWFEED_TRANSLATION(?:>>>)?[ \t]*\r?$/m)
      raise InvalidTranslation, "#{agent} did not return marked Markdown." unless result && !result[1].strip.empty?
      result[1]
    end
  end
end
