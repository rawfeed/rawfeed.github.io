---
layout: post
title: "Introducing RAWFeed Hugo"
description: "A Hugo site with terminal-inspired design, Markdown publishing, and a CLI."
tags: [hugo, releases]
---

RAWFeed Hugo brings the RAWFeed design to Hugo for blogs, personal sites and portfolios. It includes a terminal-style home page, a blog with search, tags and feeds, and a Pixels gallery.

Write content in `content/` and configure the site in `config/_default/`. The CLI supports content creation, translations and maintenance. Production builds generate static files in `public/` and optimize images.

Install Git, curl, Node.js 22.23.4 or newer, npm, Hugo Extended 0.172.0 or newer and standalone Dart Sass 1.109.0 or newer. Then run:

```sh
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-hugo.sh)"
cd rawfeed-hugo
npm run serve
```

Open [localhost:4321](http://localhost:4321). Read the [documentation]({{ '/rawfeed-hugo/docs/' | relative_url }}) or explore the [source](https://github.com/rawfeed/rawfeed-hugo).
