# website

Source of [rawfeed.github.io](https://rawfeed.github.io).

## Documentation pages

The rawfeed-jekyll documentation (`/rawfeed-jekyll/docs/`) is **not stored in this repository**. The build reads
it from the `docs/` folder of [rawfeed/rawfeed-jekyll](https://github.com/rawfeed/rawfeed-jekyll), as configured in
the `remote_docs` section of `_config.yml`. See `_plugins/remote_docs.rb` for how the Markdown is turned into pages.

To change the documentation, edit the files in `rawfeed-jekyll/docs/` and open a pull request in that repository.
The site rebuilds after the change reaches `main`.

### Preview the docs locally

Either fetch the current copy from GitHub:

```sh
npm run docs:fetch          # clones docs/ into _remote/rawfeed-jekyll
npm run serve               # http://localhost:4000/rawfeed-jekyll/docs/
```

or point the build to a local checkout of `rawfeed-jekyll` (useful while you edit the docs):

```sh
RAWFEED_JEKYLL_DOCS=../rawfeed-jekyll/docs npm run serve
```

Without either, the build prints a warning and skips the documentation pages. Set `REMOTE_DOCS_STRICT=true` to make
a missing folder fail the build instead (CI does this).

## Build and deploy

- `npm run build` builds the site into `_site/`. Use `JEKYLL_ENV=production` for the production build.
- `.github/workflows/jekyll.yml` deploys `main` to GitHub Pages. It runs on pushes to `main`, on the
  `docs-updated` event sent by rawfeed-jekyll, once a day, and on demand.
- rawfeed-jekyll sends the `docs-updated` event with the `SITE_DISPATCH_TOKEN` secret, a token that must be allowed to write to this repository (see the docs developer guide, "Writing documentation").
