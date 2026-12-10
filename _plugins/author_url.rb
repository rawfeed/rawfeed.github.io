# frozen_string_literal: true

require "net/http"
require "uri"

class AuthorUrlGenerator < Jekyll::Generator
  priority :lowest

  def generate(site)
    destinations = {}
    site.data["author_url"] = resolve(site.data.dig("options", "author"), destinations)
    site.pages.each do |page|
      next unless page.data["author"].is_a?(Hash)

      page.data["author_url"] = resolve(page.data["author"], destinations)
    end
  end

  private

  def resolve(author, destinations)
    url = nonblank(author["url"]) if author.is_a?(Hash)
    return url unless url&.start_with?("https://raw.")

    destinations.fetch(url) { destinations[url] = fetch_destination(url) }
  end

  def nonblank(value)
    return unless value.is_a?(String)

    stripped = value.strip
    stripped unless stripped.empty?
  end

  def fetch_destination(source)
    uri = http_uri(source)
    response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https",
                               open_timeout: 3, read_timeout: 5, max_retries: 0) do |http|
      http.get(uri.request_uri)
    end
    return warn_unavailable("HTTP #{response.code}") unless response.is_a?(Net::HTTPSuccess)

    destination = nonblank(response.body)
    return warn_unavailable("empty response") unless destination

    destination = "https://#{destination}" unless destination.match?(/\A[a-z][a-z\d+.-]*:/i)
    http_uri(destination)
    destination
  rescue URI::InvalidURIError, SocketError, SystemCallError, IOError, Timeout::Error,
         OpenSSL::SSL::SSLError, Net::ProtocolError => error
    warn_unavailable(error.message)
  end

  def http_uri(value)
    uri = URI.parse(value)
    return uri if uri.is_a?(URI::HTTP) && uri.host && !uri.host.empty?

    raise URI::InvalidURIError, "expected an HTTP(S) URL with a host"
  end

  def warn_unavailable(reason)
    Jekyll.logger.warn "Author URL:", "could not resolve raw author.url (#{reason})"
    nil
  end
end
