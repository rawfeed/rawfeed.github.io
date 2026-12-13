# frozen_string_literal: true

require "fileutils"
require "open3"

def capture_git(dir, *args)
  output, status = Open3.capture2("git", "-C", dir, *args)
  abort "Git inspection failed at #{dir}" unless status.success?

  output.strip
end
require "yaml"

namespace :docs do
  desc "Download the remote documentation listed in _config.yml (remote_docs) into _remote/<id>. REF=<branch|tag> overrides the ref"
  task :fetch do
    config = YAML.safe_load_file("_config.yml") || {}
    docs = Array(config["remote_docs"])
    abort "No remote_docs in _config.yml" if docs.empty?

    docs.each do |doc|
      dir = File.join("_remote", doc.fetch("id"))
      ref = ENV.fetch("REF", doc["ref"] || "main")
      path = doc["path"] || "docs"
      url = "https://github.com/#{doc.fetch('repo')}.git"

      abort "Unexpected symlink at #{dir}" if File.symlink?("_remote") || File.symlink?(dir)

      if File.directory?(File.join(dir, ".git"))
        origin = capture_git(dir, "config", "--get", "remote.origin.url")
        abort "Unexpected Git origin at #{dir}" unless origin == url
        status = capture_git(dir, "status", "--porcelain", "--untracked-files=all")
        abort "Local changes found at #{dir}; move them before fetching docs" unless status.empty?
        sh "git", "-C", dir, "fetch", "--depth", "1", "origin", ref
        sh "git", "-C", dir, "checkout", "--quiet", "--detach", "--no-overwrite-ignore", "FETCH_HEAD"
      else
        abort "Unexpected existing path at #{dir}" if File.exist?(dir)
        FileUtils.mkdir_p(File.dirname(dir))
        sh "git", "clone", "--quiet", "--depth", "1", "--filter=blob:none", "--sparse", "--branch", ref, url, dir
      end
      sh "git", "-C", dir, "sparse-checkout", "set", path
      puts "#{doc['id']}: #{url} (#{ref}) -> #{File.join(dir, path)}"
    end
  end
end
