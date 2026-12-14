# website

Source of [rawfeed.github.io](https://rawfeed.github.io).

See [Development](DEVELOPMENT.md) for local setup and documentation translation.

## Documentation pages

The rawfeed-jekyll, rawfeed-astro, rawfeed-hugo and rawfeed-11ty documentation (`/rawfeed-jekyll/docs/`, `/rawfeed-astro/docs/`, `/rawfeed-hugo/docs/` and `/rawfeed-11ty/docs/`) are not stored in this repository. The build reads them from their respective repositories, as configured in the `remote_docs` section of `_config.yml`. See `_plugins/remote_docs.rb` for how Markdown is turned into pages.

To change the documentation, edit `docs/` in the corresponding project and open a pull request there. The site rebuilds after the change reaches `main`.

### Preview the docs locally

Either fetch the current copy from GitHub:

```sh
bundle exec rawfeed doc --rawfeed-astro
bundle exec rawfeed doc --rawfeed-hugo
bundle exec rawfeed doc --rawfeed-jekyll
bundle exec rawfeed doc --rawfeed-11ty
npm run serve
```

Use `bundle exec rawfeed doc --all` or `npm run docs:fetch` to sync all four projects. The documentation cache is stored in `_remote/`. Set `RAWFEED_ASTRO_DOCS=../rawfeed-astro/docs` to preview local Astro documentation while editing, or `RAWFEED_11TY_DOCS=../rawfeed-11ty/docs` for 11ty.

You can also point the build to a local checkout of `rawfeed-jekyll` (useful while you edit the docs):

```sh
RAWFEED_JEKYLL_DOCS=../rawfeed-jekyll/docs npm run serve
```

Without either, the build prints a warning and skips the documentation pages. Set `REMOTE_DOCS_STRICT=true` to make
a missing folder fail the build instead (CI does this).

## Build and deploy

- `npm run build` builds the site into `_site/`. Use `JEKYLL_ENV=production` for the production build.
- `.github/workflows/jekyll.yml` deploys `main` to GitHub Pages. It runs on pushes to `main`, on the
  `docs-updated` event sent by rawfeed-jekyll, rawfeed-astro, rawfeed-hugo or rawfeed-11ty, once a day, and on demand. It checks out the project documentation folders before the build.
- Each project can send the `docs-updated` event with its `SITE_DISPATCH_TOKEN` secret, which must be allowed to write to this repository.

## Install a project

Run one of these commands from the directory where you want to create the project.

```sh
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-astro.sh)"
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-hugo.sh)"
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-jekyll.sh)"
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-11ty.sh)"
```

Each installer creates a clean site from a GitHub tag archive. Astro and 11ty require npm and Node.js 22.23.4 or newer. Hugo also requires Hugo Extended 0.172.0+ and Dart Sass 1.109.0+. Jekyll offers local Ruby or Docker Compose mode. Astro, Hugo and 11ty install production npm dependencies. Use `npm run serve` inside Astro, Hugo or 11ty to open the preview at `http://localhost:4321`, or the Jekyll local/Docker command at `http://localhost:4000`.

Installers download a GitHub tag tarball with `curl` and extract it with `tar`. Git is not required. By default, they use `jq` to select the highest numeric stable `x.y.z` tag. To skip tag detection and pin a version, pass `-v 1.0.1` or `-v v1.0.1`. The installer downloads the canonical `v1.0.1` tag. For example:

```sh
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-astro.sh)" -- -v 1.0.1
```

The Jekyll installer uses the `rawfeed-jekyll-starter` repository. That repository currently has no version tags, so the installer cannot download a release until a tag is created. Its pinned-version example applies once a corresponding tag exists.

The Jekyll installer asks for a destination and offers local or Docker mode.
Local mode uses Ruby 3.0 or newer, Bundler, Node.js and npm. Docker mode uses
Docker Compose. Start the preview with `npm run serve` or
`docker compose up` and open `http://localhost:4000`.

To set the destination or skip the prompts, pass arguments after `--`.

```sh
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-astro.sh)" -- "./my Astro site"
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-hugo.sh)" -- "./my Hugo site"
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-jekyll.sh)" -- --docker "./my Jekyll site"
sh -c "$(curl -fsSL https://rawfeed.github.io/install/rawfeed-11ty.sh)" -- "./my 11ty site"
```

For Jekyll, select a mode with `--local` or `--docker` when passing a destination. Options can be combined, for example `-- --docker -v 1.0.1 "./my Jekyll site"`.
