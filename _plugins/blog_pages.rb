# frozen_string_literal: true

require "digest"

module Rawfeed
  class BlogPages < Jekyll::Generator
    priority :normal
    PER_PAGE = 50

    def generate(site)
      return unless site.data.dig("options", "blog", "enable")

      tags = site.tags.keys.sort
      groups = tags.group_by { |tag| Jekyll::Utils.slugify(tag) }
      site.data["blog_tag_urls"] = {}

      options = site.data.fetch("options")
      primary = options.fetch("default").fetch("lang")
      options.fetch("languages").each_key do |lang|
        prefix = lang == primary ? "" : "/#{lang.downcase}"
        posts = site.posts.docs.reverse.select { |post| post.data.fetch("lang", primary) == lang }
        index = site.pages.find { |page| page.url == "#{prefix}/blog/" }
        index ||= page_at(site, "#{prefix}/blog/", "Blog", lang) unless posts.empty?
        next unless index
        paginate(site, index, posts)
        site.data["blog_tag_urls"][lang] = tags.each_with_object({}) do |tag, urls|
          tagged = posts.select { |post| post.data.fetch("tags", []).include?(tag) }
          next if tagged.empty?

          slug = Jekyll::Utils.slugify(tag)
          slug = "tag~#{Digest::SHA256.hexdigest(tag)}" if slug.empty? || groups.fetch(slug).size > 1
          url = "#{prefix}/blog/tags/#{slug}/"
          title = lang == "pt-BR" ? "Posts com a tag #{tag}" : "Posts tagged #{tag}"
          archive = page_at(site, url, title, lang)
          paginate(site, archive, tagged)
          urls[tag] = url
        end
      end
    end

    private

    def page_at(site, url, title, lang)
      page = Jekyll::PageWithoutAFile.new(site, site.source, url.delete_prefix("/"), "index.html")
      page.data.merge!("layout" => "blog", "title" => title, "permalink" => url, "lang" => lang)
      site.pages << page
      page
    end

    def paginate(site, index, posts)
      batches = posts.each_slice(PER_PAGE).to_a
      batches = [[]] if batches.empty?
      base = index.url
      url_for = ->(number) { number == 1 ? base : "#{base}page/#{number}/" }
      batches.each_with_index do |batch, offset|
        number = offset + 1
        page = number == 1 ? index : page_at(site, url_for.call(number), index.data["title"], index.data.fetch("lang") { site.data.dig("options", "default", "lang") })
        page.data["blog_posts"] = batch
        page.data["blog_pager"] = {
          "number" => number,
          "total" => batches.size,
          "previous" => (url_for.call(number - 1) if number > 1),
          "next" => (url_for.call(number + 1) if number < batches.size)
        }
      end
    end
  end
end
