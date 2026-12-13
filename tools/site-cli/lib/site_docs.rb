# frozen_string_literal: true

require "fileutils"
require "open3"
require "tmpdir"
require "yaml"

module SiteDocs
  ROOT = File.expand_path("../../..", __dir__)
  module_function

  def capture_git(dir, *args)
    output, status = Open3.capture2("git", "-C", dir, *args)
    abort "Git inspection failed at #{dir}" unless status.success?
    output.strip
  end

  def run_git(*args)
    abort "Documentation sync failed: #{args.join(' ')}" unless system(*args)
  end

  def fetch(selector = nil)
    config = YAML.safe_load_file(File.join(ROOT, "_config.yml")) || {}
    docs = Array(config["remote_docs"])
    abort "No remote_docs in _config.yml" if docs.empty?

    docs = docs.select { |doc| doc["id"] == selector } if selector
    abort "Unknown documentation project: #{selector}" if docs.empty?

    Dir.chdir(ROOT) do
      docs.each do |doc|
        dir = File.join("_remote", doc.fetch("id"))
        ref = ENV.fetch("REF", doc["ref"] || "main")
        path = doc["path"] || "docs"
        url = "https://github.com/#{doc.fetch('repo')}.git"

        abort "Unexpected symlink at #{dir}" if File.symlink?("_remote") || File.symlink?(dir)

        if File.directory?(File.join(dir, ".git"))
          origin = capture_git(dir, "config", "--get", "remote.origin.url")
          abort "Unexpected Git origin at #{dir}" unless origin == url
          status = capture_git(dir, "status", "--porcelain", "--untracked-files=all", "--ignored")
          abort "Local changes found at #{dir}; move them before fetching docs" unless status.empty?
        elsif File.exist?(dir) && (!File.directory?(dir) || Dir.children(dir) != [path])
          abort "Unexpected existing path at #{dir}"
        end

        FileUtils.mkdir_p("_remote")
        Dir.mktmpdir("docs-", "_remote") do |temp|
          checkout = File.join(temp, "checkout")
          snapshot = File.join(temp, "snapshot")
          backup = File.join(temp, "previous")
          run_git "git", "init", "--quiet", checkout
          run_git "git", "-C", checkout, "remote", "add", "origin", url
          run_git "git", "-C", checkout, "fetch", "--depth", "1", "--filter=blob:none", "origin", ref
          run_git "git", "-C", checkout, "sparse-checkout", "set", "--no-cone", "--", "/#{path}/"
          run_git "git", "-C", checkout, "checkout", "--quiet", "--detach", "FETCH_HEAD"
          source = File.join(checkout, path)
          abort "Documentation missing in #{url}: #{path}" if Dir.glob("#{source}/**/*.md").empty?
          abort "Unexpected symlink in #{source}" if Dir.glob("#{source}/**/*", File::FNM_DOTMATCH).any? { |file| File.symlink?(file) }

          Dir.mkdir(snapshot)
          File.rename(source, File.join(snapshot, path))
          File.rename(dir, backup) if File.exist?(dir)
          begin
            File.rename(snapshot, dir)
          rescue SystemCallError
            File.rename(backup, dir) if File.exist?(backup)
            raise
          end
        end
        puts "#{doc['id']}: #{url} (#{ref}) -> #{File.join(dir, path)}"
      end
    end
  end
end
