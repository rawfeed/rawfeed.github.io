---
layout: page
category: product
title: "rawfeed-jekyll"
repo_name: "`rawfeed-jekyll`"
description: A raw Jekyll theme for minimalists
src_url: https://github.com/rawfeed/rawfeed-jekyll
badge:
  url: https://badge.fury.io/rb/rawfeed
  img-src: https://badge.fury.io/rb/rawfeed.svg?icon=si%3Arubygems
  alt: Gem Version
  height: 18
btn:
  docs:
    title: Documentation
    url: /rawfeed-jekyll/docs/
permalink: /rawfeed-jekyll/
---

# Quick Start

## One-line installation (recommended)

```sh
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-jekyll.sh)"
```

<small>You can download and install it [HERE](https://raw.githubusercontent.com/rawfeed/rawfeed.github.io/refs/heads/main/install/rawfeed-jekyll.sh), and view the code if you’d like.</small>

The script asks whether to run the site locally or with Docker, and the name of the site folder. It checks the
prerequisites, creates the site and installs the dependencies.

Then open [http://localhost:4000](http://localhost:4000) in your browser.

For the requirements, the manual installation (local or Docker) and the other options, read the
[installation guide](/rawfeed-jekyll/docs/user-guide/installation/).

# Documentation

The full documentation is in the [`docs/`](https://github.com/rawfeed/rawfeed-jekyll/tree/main/docs) folder of the
repository. It is published here, so you can read it without leaving the site:

- [Installation](/rawfeed-jekyll/docs/user-guide/installation/): requirements, installers, first run
- [Command line (CLI)](/rawfeed-jekyll/docs/user-guide/cli/): every `rawfeed` and `npm run` command
- [Configuration](/rawfeed-jekyll/docs/user-guide/configuration/): `_config.yml` and `_data/`
- [Writing content](/rawfeed-jekyll/docs/user-guide/writing-content/): posts, drafts, pages and pixels
- [Blog](/rawfeed-jekyll/docs/user-guide/blog/), [Appearance](/rawfeed-jekyll/docs/user-guide/appearance/),
  [Contact form](/rawfeed-jekyll/docs/user-guide/contact-form/), [Resume and donate](/rawfeed-jekyll/docs/user-guide/resume-and-donate/)
- [Deployment](/rawfeed-jekyll/docs/user-guide/deployment/) and [Troubleshooting](/rawfeed-jekyll/docs/user-guide/troubleshooting/)
- For contributors: the [developer guide](/rawfeed-jekyll/docs/developer-guide/), which covers the environment,
  running the theme from its own repository, and testing

# Features

- One-command installation via Ruby gem;
- A terminal emulator on the home page with interactive commands;
- Full CLI (`rawfeed`) for managing posts, pages, pixels, and site settings;
- Smart floating TOC in posts;
- Theme change: light/dark;
- Chart in posts using Chart.js;
- Stylized Markdown;
- Avatar with flip animation and modal preview for each theme (light/dark);
- Enable/disable weblog with one command;
- Home page with about or blog — you decide with one command;
- Quick search on weblog using keyword (powered by Fuse.js);
- Weblog pagination (using `jekyll-paginate-v2`);
- YouTube video embedding in posts;
- Social network links on the home page or via terminal command;
- Feed in weblog;
- SEO-rich website;
- Entire site minified in build: html, images, css and javascript;
- Maintenance page;
- Comments on blog posts with Giscus or Disqus (only in production mode);
- Google Analytics (only in production mode);
- Pixels page (image gallery);
- Resume page with print support;
- Donation page with QR codes;
- Contact page with Google Apps Script and spam protection (Google Cloud Fraud Defense or Cloudflare Turnstile);
- Backup your entire site with one command;
- and more [here](#vendors)

# Vendors

[ Technologies and Services Used ]

This [Jekyll](https://jekyllrb.com){:target="_blank"} theme was developed using the following services and
technologies, to whom we would like to thank for their work and availability:

| Vendor | Link | Use in Theme |
| -------- | ------- | ------- |
| **Bootstrap 5** | [https://getbootstrap.com](https://getbootstrap.com/){:target="_blank"} | Framework for responsive design and base components |
| **Font Awesome** | [https://fontawesome.com](https://fontawesome.com/){:target="_blank"} | Providing vector icons |
| **Google Fonts** | [https://fonts.google.com](https://fonts.google.com/){:target="_blank"} | Styling and appearance of texts (custom fonts) |
| **Google Apps Script** | [https://developers.google.com/apps-script](https://developers.google.com/apps-script){:target="_blank"} | Email sending and form processing functionality (Contact page). |
| **Google Cloud Fraud Defense** | [https://cloud.google.com/security/products/recaptcha](https://cloud.google.com/security/products/recaptcha){:target="_blank"} | Form spam protection (Contact page, optional). |
| **Cloudflare Turnstile** | [https://www.cloudflare.com/products/turnstile/](https://www.cloudflare.com/products/turnstile/){:target="_blank"} | Form spam protection (Contact page, optional). |
| **Giscus** | [https://giscus.app](https://giscus.app/){:target="_blank"} | *GitHub Discussions-based commenting system option* |
| **Disqus** | [https://disqus.com](https://disqus.com/){:target="_blank"} | *Comment system option* |

## Donation

Click on the image below to be redirected the donation forms:

<div class="donate">
  <a class="not_arrow_blank" href="https://williamcanin.github.io/donate/" target="_blank">
    <img width="160" height="100" src="https://raw.githubusercontent.com/williamcanin/donations/main/svg/donate/donate-hand.svg" alt="Donations"/>
  </a>
</div>

# Changelog

See all version changes [here](/rawfeed-jekyll/changelog/)

# License

The theme is available as open source under the terms of [this License](/rawfeed-jekyll/license/).
