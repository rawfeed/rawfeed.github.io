Gem::Specification.new do |spec|
  spec.name = "rawfeed-site-cli"
  spec.version = "0.1.0"
  spec.summary = "Documentation commands for the RAWFeed website"
  spec.authors = ["RAWFeed"]
  spec.files = %w[exe/rawfeed lib/site_docs.rb lib/content_translation.rb lib/agent_models.rb]
  spec.bindir = "exe"
  spec.executables = ["rawfeed"]
end
