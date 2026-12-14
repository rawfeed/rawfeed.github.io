---
layout: page
category: product
title: rawfeed-11ty
description: A minimalist RAWFeed site built with Eleventy
src_url: https://github.com/rawfeed/rawfeed-11ty
btn:
  docs:
    title: Documentation
    url: /rawfeed-11ty/docs/
permalink: /rawfeed-11ty/
---

<a href="https://www.11ty.dev/"><img src="https://img.shields.io/badge/Eleventy-1.0.0-222222" alt="RAWFeed 11ty 1.0.0"></a>
<a href="https://nodejs.org/"><img src="https://img.shields.io/badge/Node.js-22.23.4%2B-339933" alt="Node.js 22.23.4 or newer"></a>
<a href="https://github.com/rawfeed/rawfeed-11ty/blob/main/LICENSE-RAWFEED-ASTRO"><img src="https://img.shields.io/badge/License-CC%20BY%204.0-blue" alt="CC BY 4.0"></a>

A customizable static site for blogs, personal pages, and portfolios, with RAWFeed's terminal-inspired design.

## Quick start

With curl, tar, jq, npm and Node.js 22.23.4 or newer installed, run:

```sh
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-11ty.sh)"
```

<small>You can view the installer script [HERE](https://raw.githubusercontent.com/rawfeed/rawfeed.github.io/refs/heads/main/install/rawfeed-11ty.sh)</small>

Open [http://localhost:4321](http://localhost:4321). Pass a destination after `--` to install elsewhere.

# Documentation

{% if site.data.remote_docs.rawfeed-11ty %}
Explore the [user guides and command reference]({{ '/rawfeed-11ty/docs/' | relative_url }}).
{% else %}
Explore the [documentation in the repository](https://github.com/rawfeed/rawfeed-11ty/tree/main/docs).
{% endif %}
The guides cover installation, content, configuration, deployment, and development.

# Features

- Terminal-style home page, blog, and standalone pages;
- Multilingual content, feeds, and photo section;
- RAWFeed CLI for site maintenance and content workflows;
- Static output generated with Eleventy.

# Technologies

Built with [Eleventy](https://www.11ty.dev/) and [Node.js](https://nodejs.org/). See the [source repository](https://github.com/rawfeed/rawfeed-11ty) for details.

# Changelog

See the [version history](https://github.com/rawfeed/rawfeed-11ty/commits/main/).

# License

The port is available under the [Creative Commons Attribution 4.0 International license](https://github.com/rawfeed/rawfeed-11ty/blob/main/LICENSE-RAWFEED-ASTRO). Historic material retained from the earlier Eleventy project remains under the [MIT License](https://github.com/rawfeed/rawfeed-11ty/blob/main/LICENSE.txt).
