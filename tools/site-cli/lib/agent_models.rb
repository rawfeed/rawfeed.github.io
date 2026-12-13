# frozen_string_literal: true

require "json"
require "open3"
require "optparse"

module AgentModels
  AGENTS = %w[codex claude opencode].freeze
  CLAUDE_ALIASES = %w[haiku sonnet opus fable].freeze

  module_function

  def run(args)
    agent = nil
    list = false
    parser = OptionParser.new do |cli|
      cli.banner = "Usage: bundle exec rawfeed ai -a AGENT --models"
      cli.on("-a", "--agent AGENT", AGENTS, "codex, claude, or opencode") { |value| agent = value }
      cli.on("--models", "List model identifiers for the selected agent") { list = true }
      cli.on("-h", "--help") { puts cli; return }
    end
    parser.parse!(args)
    abort parser.to_s unless args.empty? && agent && list

    ids = case agent
          when "codex" then codex_models
          when "opencode" then capture("opencode", "models").lines.map(&:strip).grep(%r{\A[\w.@-]+/\S+\z})
          when "claude"
            warn "Claude Code model aliases. Use /model inside Claude Code to see what your account can use."
            CLAUDE_ALIASES
          end

    abort "No models found for #{agent}." if ids.empty?
    puts ids.uniq
  rescue OptionParser::ParseError, SystemCallError => e
    abort e.message
  end

  def codex_models
    data = JSON.parse(capture("codex", "debug", "models"))
    models = data.is_a?(Hash) ? data["models"] : data
    abort "Unexpected Codex model list format." unless models.is_a?(Array)

    models.filter_map do |model|
      next unless model.is_a?(Hash) && model["visibility"] != "hide"

      slug = model["slug"]
      slug if slug.is_a?(String) && slug.match?(/\A[\w.-]+\z/)
    end
  rescue JSON::ParserError
    abort "Could not read the Codex model list as JSON."
  end

  def capture(program, *arguments)
    out, err, status = Open3.capture3(program, *arguments, stdin_data: "")
    return out if status.success?

    warn err.strip unless err.strip.empty?
    abort "#{program} could not list models (exit #{status.exitstatus || status.termsig})."
  rescue Errno::ENOENT
    abort "#{program} was not found on PATH. Install its CLI and try again."
  end
end
