---
layout: page
title: rawfeed-astro
permalink: /rawfeed-astro/
---
# RAWFeed-astro

An open-source theme and static site built with Astro. It brings RAWFeed's terminal-inspired design to a standalone project.

{% if site.data.remote_docs.rawfeed-astro %}
[Documentation]({{ '/rawfeed-astro/docs/' | relative_url }})
{% else %}
[Documentation](https://github.com/rawfeed/rawfeed-astro/tree/main/docs)
{% endif %}
· [Source on GitHub](https://github.com/rawfeed/rawfeed-astro)
· <a href="{{ '/install/rawfeed-astro.sh' | relative_url }}" download>Download the installer</a>

## Quick start

With Git, npm and Node.js 22.23.4 or newer installed, run:

```bash
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-astro.sh)"
cd rawfeed-astro
npm run serve
```

Open [http://localhost:4321](http://localhost:4321). Pass a destination after `--` to install elsewhere.
