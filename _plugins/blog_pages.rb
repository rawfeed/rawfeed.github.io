# frozen_string_literal: true

require "digest"

module Rawfeed
  class BlogPages < Jekyll::Generator
    priority :normal
    PER_PAGE = 50

    def generate(site)
      return unless site.data.dig("options", "blog", "enable")

      index = site.pages.find { |page| page.url == "/blog/" }
      return unless index

      paginate(site, index, site.posts.docs.reverse)
      tags = site.tags.keys.sort
      groups = tags.group_by { |tag| Jekyll::Utils.slugify(tag) }
      site.data["blog_tag_urls"] = tags.to_h do |tag|
        slug = Jekyll::Utils.slugify(tag)
        slug = "tag~#{Digest::SHA256.hexdigest(tag)}" if slug.empty? || groups.fetch(slug).size > 1
        url = "/blog/tags/#{slug}/"
        archive = page_at(site, url, "Posts tagged #{tag}")
        paginate(site, archive, site.tags.fetch(tag).sort.reverse)
        [tag, url]
      end
    end

    private

    def page_at(site, url, title)
      page = Jekyll::PageWithoutAFile.new(site, site.source, url.delete_prefix("/"), "index.html")
      page.data.merge!("layout" => "blog", "title" => title, "permalink" => url)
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
        page = number == 1 ? index : page_at(site, url_for.call(number), index.data["title"])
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
