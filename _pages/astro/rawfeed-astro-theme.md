---
layout: page
category: product
title: rawfeed-astro
description: A minimalist RAWFeed site built with Astro
src_url: https://github.com/rawfeed/rawfeed-astro
btn:
  docs:
    title: Documentation
    url: /rawfeed-astro/docs/
permalink: /rawfeed-astro/
---

<a href="https://astro.build"><img src="https://img.shields.io/badge/Astro-7.5%2B-BC52EE" alt="Astro 7.5+"></a>
<a href="https://nodejs.org/"><img src="https://img.shields.io/badge/Node.js-22.23.4%2B-339933" alt="Node.js 22.23.4 or newer"></a>
<a href="https://github.com/rawfeed/rawfeed-astro/blob/main/LICENSE"><img src="https://img.shields.io/badge/License-CC%20BY%204.0-blue" alt="CC BY 4.0"></a>

A customizable static site for blogs, personal pages, and portfolios, with RAWFeed's terminal-inspired design.

## Quick start

With Git, npm and Node.js 22.23.4 or newer installed, run:

```bash
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-astro.sh)"
```

<small>You can download and install it [HERE](https://raw.githubusercontent.com/rawfeed/rawfeed.github.io/refs/heads/main/install/rawfeed-astro.sh), and view the code if you’d like.</small>

Open [http://localhost:4321](http://localhost:4321). Pass a destination after `--` to install elsewhere.


# Documentation

{% if site.data.remote_docs.rawfeed-astro %}
Explore the [user guides and command reference]({{ '/rawfeed-astro/docs/' | relative_url }}).
{% else %}
Explore the [documentation in the repository](https://github.com/rawfeed/rawfeed-astro/tree/main/docs).
{% endif %}
The guides cover installation, content, configuration, deployment, and development.

# Features

- Terminal-style home page with navigation and theme and language selection;
- Blog with search, tags, categories, archives, and Atom and JSON feed options;
- Pixels gallery and pages for a résumé, contact, donations, and license;
- Light and dark themes and localized content;
- Content helpers for alerts, tabs, expandable details, charts, images, and video;
- Optimized images and minified static output;
- RAWFeed CLI for managing your site and content.

# Technologies

Built with [Astro](https://astro.build/), [Node.js](https://nodejs.org/) and the open-source tools used by the project. See the [source repository](https://github.com/rawfeed/rawfeed-astro) for details.

## Donation

Support the project through the donation page:

<div class="donate">
  <a class="not_arrow_blank" href="https://williamcanin.github.io/donate/" target="_blank">
    <img width="160" height="100" src="https://raw.githubusercontent.com/williamcanin/donations/main/svg/donate/donate-hand.svg" alt="Donations"/>
  </a>
</div>

# Changelog

See the [version history](https://github.com/rawfeed/rawfeed-astro/commits/main/).

# License

The project is available under the [Creative Commons Attribution 4.0 International license](https://github.com/rawfeed/rawfeed-astro/blob/main/LICENSE).
