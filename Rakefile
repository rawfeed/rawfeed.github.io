# frozen_string_literal: true

require "fileutils"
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

      if File.directory?(File.join(dir, ".git"))
        sh "git", "-C", dir, "fetch", "--depth", "1", "origin", ref
        sh "git", "-C", dir, "checkout", "--quiet", "--force", "FETCH_HEAD"
      else
        FileUtils.rm_rf(dir)
        FileUtils.mkdir_p(File.dirname(dir))
        sh "git", "clone", "--quiet", "--depth", "1", "--filter=blob:none", "--sparse", "--branch", ref, url, dir
      end
      sh "git", "-C", dir, "sparse-checkout", "set", path
      puts "#{doc['id']}: #{url} (#{ref}) -> #{File.join(dir, path)}"
    end
  end
end
