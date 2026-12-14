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
    pages = %w[page:translate pages:translate].include?(command)
    items_required = %w[page:translate post:translate].include?(command)
    options = {}
    parser = OptionParser.new do |cli|
      cli.banner = "Usage: bundle exec rawfeed #{command} -a AGENT#{docs ? ' -p PROJECT' : items_required ? ' -i ITEMS' : ' [-i ITEMS]'}"
      cli.on("-a", "--agent AGENT", AgentModels::AGENTS) { |value| options[:agent] = value }
      cli.on("-p", "--project PROJECT") { |value| options[:project] = value } if docs
      cli.on("-m", "--model MODEL", "Model passed to the selected agent") { |value| options[:model] = value }
      cli.on("-e", "--effort LEVEL", EFFORTS, "low, medium, or high (Codex and Claude only)") do |value|
        options[:effort] = value
      end
      cli.on("-i", "--items ITEMS", "all, a filename or a relative path") { |value| options[:items] = value } unless docs
      cli.on("--force") { options[:force] = true }
      cli.on("-h", "--help") { puts cli; return }
    end
    parser.parse!(args)
    abort parser.to_s unless args.empty? && options[:agent] && (!docs || options[:project]) && (!items_required || options[:items])

    agent = options.fetch(:agent)
    abort "--effort is supported only by Codex and Claude." if agent == "opencode" && options[:effort]

    config = YAML.safe_load_file(File.join(SiteDocs::ROOT, "_data/options.yml"))
    primary = config.fetch("default").fetch("lang")
    languages = config.fetch("languages")
    unless languages.is_a?(Hash) && languages.key?(primary) &&
           languages.keys.all? { |lang| lang.is_a?(String) && lang.match?(/\A[a-z]{2,8}(?:-[a-z0-9]{1,8})*\z/i) } &&
           languages.keys.map(&:downcase).uniq.size == languages.size
      abort "Configure unique language codes in languages, including default.lang."
    end
    targets = languages.reject { |lang, _| lang == primary }
    abort "No translation languages configured." if targets.empty?

    source, files = if docs
                      docs_paths(options.fetch(:project), primary)
                    else
                      content_paths(pages ? "_pages" : "_posts", primary, languages.keys)
                    end
    files = select_items(files, options.fetch(:items, "all"))
    instructions = File.read(SKILL)
    instructions += "\nIn YAML front matter, translate only string values at title, description, subtitle, and btn.docs.title. Preserve all other keys and values."

    post_site = nil
    skipped = 0
    written = 0
    failures = []
    targets.each do |lang, label|
      destination = docs ? File.join(SiteDocs::ROOT, "docs", lang.downcase, options.fetch(:project)) : File.join(source, lang.downcase)
      if docs && File.directory?(destination) && File.identical?(source, destination)
        abort "Documentation source and destination are the same: #{destination}"
      end
      existing_pages = pages ? translated_pages(destination) : {}
      prompt = "#{instructions}\nTranslate from #{languages.fetch(primary)} (#{primary}) into #{label} (#{lang})."
      files.each do |relative|
        source_path = File.join(source, relative)
        target = File.join(destination, relative)
        if pages
          permalink = "/#{lang.downcase}#{page_permalink(source_path)}"
          target = existing_pages.fetch(permalink, target)
          abort "Conflicting translation path: #{target}" if File.exist?(target) && page_permalink(target) != permalink
        end
        if File.exist?(target) && !options[:force]
          skipped += 1
          next
        end

        original = File.read(source_path, encoding: "UTF-8")
        begin
          translated = translate_document(agent, original, instructions: prompt, model: options[:model], effort: options[:effort])
        rescue InvalidTranslation => e
          failures << "#{lang}:#{relative}"
          warn "#{lang}:#{relative}: #{e.message}"
          next
        end

        if pages
          translated = localize_metadata(translated, permalink, lang)
        elsif !docs
          post_site ||= load_post_site
          translated = localize_post(translated, source_path, post_site, lang)
        end
        FileUtils.mkdir_p(File.dirname(target))
        Tempfile.create(["translation-", ".md"], File.dirname(target)) do |file|
          file.write(translated)
          file.close
          File.rename(file.path, target)
        end
        existing_pages[permalink] = target if pages
        puts "Translated #{target.delete_prefix("#{SiteDocs::ROOT}/")}"
        written += 1
      end
    end
    puts "Translations: #{written} written, #{skipped} existing files skipped, #{failures.size} failed."
    abort "Failed files: #{failures.join(', ')}" unless failures.empty?
  rescue OptionParser::ParseError, Psych::Exception, SystemCallError => e
    abort e.message
  end

  def select_items(files, items)
    abort "No source files found." if files.empty?
    return files if items == "all"
    matches = if items.include?("/")
                files.select { |path| path == items.delete_prefix("./") }
              else
                files.select { |path| File.basename(path) == items }
              end
    abort "Unknown source file: #{items}" if matches.empty?
    abort "Ambiguous source file: #{matches.join(', ')}" if matches.size > 1
    matches
  end

  def docs_paths(project, primary)
    config = YAML.safe_load_file(File.join(SiteDocs::ROOT, "_config.yml"))
    doc = config.fetch("remote_docs").find { |entry| entry["id"] == project }
    abort "Unknown documentation project: #{project}" unless doc

    if primary == doc.fetch("lang")
      override = ENV[doc["env"]].to_s
      path = override.empty? ? File.join("_remote", project, doc.fetch("path", "docs")) : override
    else
      path = File.join("docs", primary.downcase, project)
    end
    source = File.expand_path(path, SiteDocs::ROOT)
    files = Dir.glob("**/*.md", base: source).sort
    abort "Missing #{primary} documentation for #{project} in #{source}." if files.empty?
    [source, files]
  end

  def content_paths(directory, primary, languages)
    source = File.join(SiteDocs::ROOT, directory)
    locale_dirs = languages.map(&:downcase)
    files = Dir.glob("**/*.{md,markdown}", base: source).sort.select do |path|
      next false if path.include?("/") && locale_dirs.include?(path.split("/", 2).first)

      metadata = File.read(File.join(source, path), encoding: "UTF-8")[FRONT_MATTER, 1]
      metadata && (YAML.safe_load(metadata, permitted_classes: [Date, Time]) || {}).fetch("lang", primary) == primary
    end
    [source, files]
  end

  def page_permalink(path)
    metadata = File.read(path, encoding: "UTF-8")[FRONT_MATTER, 1]
    permalink = YAML.safe_load(metadata.to_s, permitted_classes: [Date, Time])&.fetch("permalink", nil)
    abort "Page requires an absolute permalink: #{path}" unless permalink.is_a?(String) && permalink.start_with?("/")

    permalink
  end

  def translated_pages(destination)
    Dir.glob(File.join(destination, "**/*.{md,markdown}")).to_h { |path| [page_permalink(path), path] }
  end

  def load_post_site
    require "jekyll"
    config = Jekyll.configuration("source" => SiteDocs::ROOT, "config" => File.join(SiteDocs::ROOT, "_config.yml"))
    Jekyll::Site.new(config)
  end

  def localize_post(markdown, source_path, site, lang)
    post = Jekyll::Document.new(source_path, site: site, collection: site.posts)
    post.read
    localize_metadata(markdown, "/#{lang.downcase}#{post.url}")
  end

  def localize_metadata(markdown, permalink, lang)
    match = markdown.match(FRONT_MATTER)
    abort "Translation front matter is missing." unless match

    metadata = YAML.safe_load(match[1], permitted_classes: [Date, Time])
    metadata["lang"] = lang
    metadata["permalink"] = permalink
    "#{YAML.dump(metadata)}---\n#{match.post_match}"
  end

  def same_metadata?(original, translated)
    source, target = [original, translated].map { |markdown| markdown[FRONT_MATTER, 1] }
    return source.nil? && target.nil? if source.nil? || target.nil?

    before, after = [source, target].map { |yaml| YAML.safe_load(yaml, permitted_classes: [Date, Time]) }
    before.is_a?(Hash) && after.is_a?(Hash) && same_metadata_value?(before, after, [])
  rescue Psych::Exception
    false
  end

  def same_metadata_value?(before, after, path)
    if before.is_a?(Hash)
      return false unless after.is_a?(Hash) && before.size == after.size && before.keys.all? { |key| after.key?(key) }

      return before.all? { |key, value| same_metadata_value?(value, after[key], path + [key]) }
    end

    readable = [%w[title], %w[description], %w[subtitle], %w[btn docs title]]
    return after.is_a?(String) if before.is_a?(String) && readable.include?(path)

    before == after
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
    unless protected_text(original) == protected_text(translated)
      raise InvalidTranslation, "Translation changed code, templates or links."
    end
    unless same_metadata?(original, translated)
      raise InvalidTranslation, "Translation changed protected YAML front matter or returned invalid YAML."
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
        raise InvalidTranslation, "#{agent} failed (exit #{status.exitstatus || status.termsig}): #{details.lines.last(4).join.strip}"
      end
      out = File.read(answer) if File.file?(answer)
      result = out.match(/^<<<RAWFEED_TRANSLATION[ \t]*\r?\n(.+?)^RAWFEED_TRANSLATION(?:>>>)?[ \t]*\r?$/m)
      raise InvalidTranslation, "#{agent} did not return marked Markdown." unless result && !result[1].strip.empty?
      result[1]
    end
  end
end
