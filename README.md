# website

Source of [rawfeed.github.io](https://rawfeed.github.io).

## Documentation pages

The rawfeed-jekyll and rawfeed-astro documentation (`/rawfeed-jekyll/docs/` and `/rawfeed-astro/docs/`) are not stored in this repository. The build reads them from their respective repositories, as configured in the `remote_docs` section of `_config.yml`. See `_plugins/remote_docs.rb` for how Markdown is turned into pages.

To change the documentation, edit `docs/` in the corresponding project and open a pull request there. The site rebuilds after the change reaches `main`.

### Preview the docs locally

Either fetch the current copy from GitHub:

```sh
npm run docs:fetch          # clones docs/ into _remote/rawfeed-jekyll
npm run serve               # http://localhost:4000/rawfeed-jekyll/docs/
```

The fetch task retrieves every repository in `remote_docs`, including rawfeed-astro. Set `RAWFEED_ASTRO_DOCS=../rawfeed-astro/docs` to preview local Astro documentation while editing.

or point the build to a local checkout of `rawfeed-jekyll` (useful while you edit the docs):

```sh
RAWFEED_JEKYLL_DOCS=../rawfeed-jekyll/docs npm run serve
```

Without either, the build prints a warning and skips the documentation pages. Set `REMOTE_DOCS_STRICT=true` to make
a missing folder fail the build instead (CI does this).

## Build and deploy

- `npm run build` builds the site into `_site/`. Use `JEKYLL_ENV=production` for the production build.
- `.github/workflows/jekyll.yml` deploys `main` to GitHub Pages. It runs on pushes to `main`, on the
  `docs-updated` event sent by rawfeed-jekyll or rawfeed-astro, once a day, and on demand. It checks out both documentation folders before the build.
- Each project can send the `docs-updated` event with its `SITE_DISPATCH_TOKEN` secret, which must be allowed to write to this repository.
