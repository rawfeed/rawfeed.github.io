# frozen_string_literal: true

module Rawfeed
  class Translations < Jekyll::Generator
    priority :lowest

    def generate(site)
      entries = (site.pages + site.posts.docs).to_h { |entry| [entry.url, entry] }
      site.data["translations"] = entries.each_with_object({}) do |(url, entry), translations|
        target = if entry.data["lang"] == "pt-BR"
                   url.delete_prefix("/pt-br")
                 else
                   "/pt-br#{url}"
                 end
        translations[url] = target if entries.key?(target) && url != target
      end
    end
  end
end
