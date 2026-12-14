# frozen_string_literal: true

module Rawfeed
  class Translations < Jekyll::Generator
    priority :lowest

    def generate(site)
      options = site.data.fetch("options")
      primary = options.fetch("default").fetch("lang")
      languages = options.fetch("languages")
      groups = (site.pages + site.posts.docs).group_by do |entry|
        lang = entry.data.fetch("lang", primary)
        lang == primary ? entry.url : entry.url.delete_prefix("/#{lang.downcase}")
      end

      site.data["translation_links"] = {}
      site.data["translations"] = {}
      groups.each_value do |entries|
        versions = entries.to_h { |entry| [entry.data.fetch("lang", primary), entry.url] }
        entries.each do |entry|
          lang = entry.data.fetch("lang", primary)
          alternate = languages.keys.filter_map do |code|
            url = versions[code]
            { "lang" => code, "label" => languages.fetch(code), "url" => url } if code != lang && url
          end
          site.data["translation_links"][entry.url] = alternate
          legacy = versions[lang == primary ? "pt-BR" : primary]
          site.data["translations"][entry.url] = legacy if legacy && legacy != entry.url
        end
      end
    end
  end
end
