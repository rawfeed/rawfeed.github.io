# frozen_string_literal: true

# Remote docs
# ------------------------------------------------------------------------------------------------
# Renders Markdown documentation that lives in ANOTHER repository (e.g. rawfeed-jekyll/docs) as
# pages of this site. The docs are not stored here: the CI checks them out before the build
# (see .github/workflows/jekyll.yml) and `npm run docs:fetch` does the same locally.
#
# _config.yml:
#   remote_docs:
#     - id: rawfeed-jekyll              # key in site.data.remote_docs and _remote/<id>
#       title: "rawfeed-jekyll docs"
#       repo: rawfeed/rawfeed-jekyll    # GitHub repository
#       ref: main                       # branch/tag used by CI, docs:fetch and "Edit on GitHub"
#       path: docs                      # docs folder inside the repository
#       url: /rawfeed-jekyll/docs/      # base URL on this site
#       env: RAWFEED_JEKYLL_DOCS        # optional: local folder that overrides the checkout
#       layout: remote-docs             # optional (default: remote-docs)
#       sections: [user-guide, developer-guide]  # optional: order of the folders
#
# Conventions of the docs folder (they also render on GitHub):
#   - README.md is the index of its folder;
#   - "NN-" prefixes give the order and are removed from the URL (01-installation.md -> installation/);
#   - the title is the first "# H1" (or front matter "title");
#   - links between docs are relative links to .md files; they are rewritten to site URLs;
#   - Liquid is NOT processed (docs show Liquid examples literally).
#
# Set REMOTE_DOCS_STRICT=true to fail the build when the docs folder is missing (CI).

require "pathname"

module RemoteDocs
  INDEX_NAMES = %w[README.md index.md].freeze
  PREFIX = /\A\d+[-_]/
  EXTERNAL = %r{\A(?:[a-z][a-z0-9+.-]*:|#|/)}i

  # A file copied as-is from the docs folder (images, etc.).
  class Asset < Jekyll::StaticFile
    def initialize(site, source_path, url)
      @source_path = source_path
      @asset_url = url
      super(site, site.source, File.dirname(url), File.basename(url))
    end

    def path
      @source_path
    end

    def url
      @asset_url
    end

    def destination(dest)
      File.join(dest, @asset_url)
    end
  end

  class Generator < Jekyll::Generator
    safe true
    priority :high

    def generate(site)
      Array(site.config["remote_docs"]).each do |config|
        Collection.new(site, config).build
      end
    end
  end

  class Collection
    attr_reader :site, :config

    def initialize(site, config)
      @site = site
      @config = config
      @warnings = []
    end

    def id
      config.fetch("id")
    end

    def base_url
      url = config["url"] || "/#{id}/"
      url = "/#{url}" unless url.start_with?("/")
      url.end_with?("/") ? url : "#{url}/"
    end

    def repo_path
      (config["path"] || "docs").sub(%r{/+\z}, "")
    end

    def ref
      config["ref"] || "main"
    end

    def build
      root = resolve_root
      return missing! unless root

      @root = root
      @entries = Dir.glob("**/*.md", base: root).sort.map { |rel| read_entry(rel) }
      @by_rel = @entries.to_h { |e| [e[:rel], e] }
      @assets = {}

      ordered = ordered_entries
      ordered.each_with_index do |entry, i|
        site.pages << build_page(entry, i.zero? ? nil : ordered[i - 1], ordered[i + 1])
      end
      @assets.each { |rel, url| site.static_files << Asset.new(site, File.join(root, rel), url) }

      (site.data["remote_docs"] ||= {})[id] = navigation
      @warnings.uniq.each { |w| Jekyll.logger.warn "RemoteDocs:", w }
      Jekyll.logger.info "RemoteDocs:", "#{id}: #{@entries.size} pages from #{root}"
    end

    private

    # -- source ---------------------------------------------------------------------------------

    def resolve_root
      candidates = []
      env = config["env"]
      candidates << ENV[env] if env && ENV[env] && !ENV[env].empty?
      candidates << File.join(site.source, "_remote", id, repo_path)
      candidates.map { |c| File.expand_path(c, site.source) }.find { |c| File.directory?(c) }
    end

    def missing!
      hint = config["env"] ? " or set #{config['env']}=<path to the docs folder>" : ""
      message = "#{id}: docs folder not found. Run `npm run docs:fetch`#{hint}. Skipping #{base_url}."
      raise Jekyll::Errors::FatalException, "RemoteDocs: #{message}" if ENV["REMOTE_DOCS_STRICT"] == "true"

      Jekyll.logger.warn "RemoteDocs:", message
    end

    # -- entries --------------------------------------------------------------------------------

    def read_entry(rel)
      raw = File.read(File.join(@root, rel), encoding: "UTF-8")
      data = {}
      if raw =~ /\A---\s*\n(.*?\n?)^---\s*$\n?/m
        data = SafeYAML.load(Regexp.last_match(1)) || {}
        raw = Regexp.last_match.post_match
      end

      dir = File.dirname(rel)
      dir = "" if dir == "."
      name = File.basename(rel)
      index = INDEX_NAMES.include?(name)
      stem = File.basename(rel, ".md")

      {
        rel: rel,
        dir: dir,
        index: index,
        order: index ? -1 : (stem[/\A\d+/] || "9999").to_i,
        url: url_for(dir, index ? nil : stem),
        title: (data["title"] || raw[/^#\s+(.+?)\s*#*\s*$/, 1] || humanize(stem)).strip,
        data: data,
        body: raw
      }
    end

    def url_for(dir, stem)
      parts = dir.split("/").map { |seg| slug(seg) }
      parts << slug(stem) if stem
      parts.empty? ? base_url : "#{base_url}#{parts.join('/')}/"
    end

    def slug(name)
      name.sub(PREFIX, "")
    end

    def humanize(name)
      slug(name).tr("-_", " ").capitalize
    end

    # root README, root pages, then each folder (README first, pages by prefix).
    # Folders follow the "sections" list of the config, then their "NN-" prefix and name.
    def ordered_entries
      sort = ->(list) { list.sort_by { |e| [e[:order], e[:rel]] } }
      roots, nested = @entries.partition { |e| e[:dir].empty? }
      groups = nested.group_by { |e| e[:dir].split("/").first }
      sections = Array(config["sections"])
      keys = groups.keys.sort_by do |k|
        [sections.index(k) || sections.size, (k[/\A\d+/] || "9999").to_i, k]
      end
      sort.call(roots) + keys.flat_map { |key| sort.call(groups[key]) }
    end

    def navigation
      roots, nested = ordered_entries.partition { |e| e[:dir].empty? }
      home = roots.find { |e| e[:index] }
      sections = []
      root_pages = roots.reject { |e| e[:index] }
      sections << { "title" => nil, "url" => nil, "pages" => root_pages.map { |e| link(e) } } unless root_pages.empty?

      nested.group_by { |e| e[:dir].split("/").first }.each do |key, entries|
        index = entries.find { |e| e[:index] && e[:dir] == key }
        sections << {
          "title" => index ? index[:title] : humanize(key),
          "url" => index ? index[:url] : nil,
          "pages" => (entries - [index]).map { |e| link(e) }
        }
      end

      {
        "id" => id,
        "title" => config["title"] || id,
        "url" => base_url,
        "repo" => config["repo"],
        "ref" => ref,
        "home" => home ? link(home) : { "title" => config["title"] || id, "url" => base_url },
        "sections" => sections
      }
    end

    def link(entry)
      entry && { "title" => entry[:title], "url" => entry[:url] }
    end

    # -- pages ----------------------------------------------------------------------------------

    def build_page(entry, prev_entry, next_entry)
      page = Jekyll::PageWithoutAFile.new(site, site.source, entry[:url].delete_prefix("/"), "index.md")
      page.content = rewrite_links(entry)
      page.data.merge!(entry[:data])
      page.data["layout"] ||= config["layout"] || "remote-docs"
      page.data["title"] = entry[:title]
      page.data["description"] ||= summary(entry[:body])
      page.data["permalink"] = entry[:url]
      page.data["render_with_liquid"] = false
      page.data["remote_docs"] = id
      page.data["docs_file"] = entry[:rel]
      page.data["prev"] = link(prev_entry)
      page.data["next"] = link(next_entry)
      if config["repo"]
        file = "#{repo_path}/#{entry[:rel]}"
        page.data["edit_url"] = "https://github.com/#{config['repo']}/edit/#{ref}/#{file}"
        page.data["source_url"] = "https://github.com/#{config['repo']}/blob/#{ref}/#{file}"
      end
      page
    end

    # first plain paragraph of the page, used as meta description
    def summary(body)
      para = body.split(/\n\s*\n/).map(&:strip).find do |block|
        !block.empty? && !block.start_with?("#", "```", "~~~", "|", ">", "-", "*", "<", "![")
      end
      return nil unless para

      para.gsub(/\[([^\]]*)\]\([^)]*\)/, '\1').gsub(/[`*_]/, "").gsub(/\s+/, " ")[0, 160]
    end

    # Rewrites relative links outside code blocks and inline code.
    def rewrite_links(entry)
      fence = nil
      entry[:body].lines.map do |line|
        if (marker = line[/\A\s*(`{3,}|~{3,})/, 1])
          if fence.nil?
            fence = marker
          elsif marker.start_with?(fence)
            fence = nil
          end
          next line
        end
        next line if fence

        line.split(/(`+[^`]*`+)/).map.with_index do |part, i|
          i.odd? ? part : rewrite_part(part, entry)
        end.join
      end.join
    end

    def rewrite_part(text, entry)
      text = text.gsub(/(\]\(\s*<?)([^)\s>]+)(>?(?:\s+"[^"]*")?\s*\))/) do
        "#{Regexp.last_match(1)}#{resolve(Regexp.last_match(2), entry)}#{Regexp.last_match(3)}"
      end
      text.gsub(/\A(\s{0,3}\[[^\]]+\]:\s*)(\S+)/) do
        "#{Regexp.last_match(1)}#{resolve(Regexp.last_match(2), entry)}"
      end
    end

    def resolve(target, entry)
      return target if target.match?(EXTERNAL)

      path, fragment = target.split("#", 2)
      anchor = fragment ? "##{fragment}" : ""
      rel = Pathname.new(entry[:dir].empty? ? "." : entry[:dir]).join(path).cleanpath.to_s

      # outside the docs folder (e.g. ../CHANGELOG.md): link to the file on GitHub
      if rel.start_with?("..")
        repo_file = Pathname.new(repo_path).join(rel).cleanpath.to_s
        return target unless config["repo"] && !repo_file.start_with?("..")

        return "https://github.com/#{config['repo']}/blob/#{ref}/#{repo_file}#{anchor}"
      end

      absolute = File.join(@root, rel)
      if File.directory?(absolute)
        index = INDEX_NAMES.map { |n| rel == "." ? n : "#{rel}/#{n}" }.find { |r| @by_rel.key?(r) }
        return "#{@by_rel[index][:url]}#{anchor}" if index
      elsif (doc = @by_rel[rel])
        return "#{doc[:url]}#{anchor}"
      elsif File.file?(absolute)
        @assets[rel] = "#{base_url}#{rel}"
        return "#{base_url}#{rel}#{anchor}"
      end

      @warnings << "#{entry[:rel]}: broken link '#{target}'"
      target
    end
  end
end
