---
layout: post
title: "Introducing RAWFeed Jekyll"
description: "A terminal-inspired Jekyll theme with Markdown publishing, a Ruby CLI, and a starter project for local or Docker development."
tags: [jekyll, releases]
---

RAWFeed Jekyll brings a terminal-inspired design and a practical publishing workflow to Jekyll. It is built for personal sites, developer blogs, and portfolios that can be deployed as static files.

## From Markdown to a static site

The theme provides a terminal-style home page, a weblog, and **Pixels**, a separate collection for short, image-led entries. Markdown holds the content, Liquid and Sass handle presentation, and YAML controls the site configuration. The starter also provides examples for pages such as a résumé, contact, donations, and licenses, so you can begin with a layout and replace the sample content as you go.

The theme is distributed as the `rawfeed` Ruby gem. The starter project includes npm scripts that wrap the Ruby CLI and supports a local setup or Docker Compose. The [installation guide]({{ '/rawfeed-jekyll/docs/user-guide/installation/' | relative_url }}) lists the requirements for each option.

## Start a site with the gem

With Ruby 3 or newer and Bundler installed, create a site and start the development server.

```sh
gem install rawfeed
rawfeed new my-site
cd my-site
bundle install
bundle exec rawfeed serve
```

Open [localhost:4000](http://localhost:4000). From the site directory, `bundle exec rawfeed create:draft` starts an article, and `bundle exec rawfeed post:draft` moves a selected draft into the posts collection. When the site is ready, `bundle exec rawfeed build` writes the production files to `_site/`.

Explore the [theme preview]({{ '/rawfeed-jekyll/preview/' | relative_url }}), read the [CLI guide]({{ '/rawfeed-jekyll/docs/user-guide/cli/' | relative_url }}), or browse the [source on GitHub](https://github.com/rawfeed/rawfeed-jekyll).
