---
layout: post
title: "Introducing RAWFeed Astro"
description: "A static site starter for Astro with terminal-inspired layouts, Markdown publishing, multilingual content, and a CLI for everyday maintenance."
tags: [astro, releases]
---

RAWFeed Astro brings the RAWFeed design and publishing workflow to Astro. It gives developer blogs, personal sites, and portfolios a starting point with a terminal-inspired home page, a weblog, and a flexible static build.

## A publishing workflow built around files

Write the home page in `index.md`, keep drafts in `_drafts/`, and publish articles from `_posts/`. Standalone pages and image-led Pixels entries live in their own collections. Markdown and YAML front matter carry the content and metadata, while `_config/` holds settings for appearance, languages, and integrations.

The weblog supports tags and pagination. The site can generate feeds and a sitemap, and the CLI can prepare additional languages with separate files for their content and interface text. Production builds minify the output and generate WebP and AVIF alternatives for JPEG and PNG images.

## Get started

With Git, curl, Node.js 22.23.4 or newer and npm installed, run the installer and start the development server.

```sh
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-astro.sh)"
cd rawfeed-astro
npm run serve
```

Open [localhost:4321](http://localhost:4321). Run `npm run rawfeed -- create:draft` to start an article or `npm run rawfeed -- lang:add es` to prepare a Spanish language version. When you are ready to deploy, `npm run build` writes the static site to `dist/`. Run `npm run preview` to review that build locally and `npm run rawfeed -- doctor --all` to check the output and site configuration.

Read the [installation guide]({{ '/rawfeed-astro/docs/user-guide/installation/' | relative_url }}), browse the [CLI commands]({{ '/rawfeed-astro/docs/user-guide/commands/' | relative_url }}), or explore the [source on GitHub](https://github.com/rawfeed/rawfeed-astro).
