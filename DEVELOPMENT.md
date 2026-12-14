# Developing rawfeed.github.io

The website is a Jekyll site. Use Git, Ruby 3.3 or newer, Bundler (see
`Gemfile.lock`), and Node.js 20 or newer with npm. The public project installers
have their own requirements.

```sh
bundle install
npm ci
bundle exec rawfeed doc --all
npm run serve
```

Open http://localhost:4000. To build and minify the production output in
`_site/`, run `REMOTE_DOCS_STRICT=true npm run build`.

## Common commands

| Command | When to use it |
| --- | --- |
| `npm run serve` | Preview the site locally with live reload. |
| `npm run build` | Generate and minify the production site in `_site/`. |
| `npm run docs:fetch` | Download or refresh the English documentation for both projects. This is also available as `bundle exec rake docs:fetch`. |
| `npm run clean:cache` | Clear Jekyll's output and caches. |
| `npm run clean:all` | Clear Jekyll's output and caches and remove installed dependencies. Run `npm ci` to reinstall them. |
| `npm run help` | Show the npm command menu. |
| `npm run rake:tasks` | List the available Rake tasks. |

## Documentation

`bundle exec rawfeed doc --all` fetches the English documentation for every
configured project. Use `--rawfeed-astro`, `--rawfeed-hugo`,
`--rawfeed-jekyll` or `--rawfeed-11ty` to fetch one project from
the repositories and refs configured in `_config.yml`. The generated cache
stores only `_remote/<project>/docs/`. Edit the English originals in their
upstream repositories. To preview unpublished source changes, set
`RAWFEED_ASTRO_DOCS`, `RAWFEED_HUGO_DOCS`, `RAWFEED_JEKYLL_DOCS` or
`RAWFEED_11TY_DOCS` to a local documentation directory. The English docs are
the source of truth; translated pages are matched by their original Markdown paths.

## Translation

Install and authenticate one of the supported agent CLIs (Codex, Claude Code,
or OpenCode) on your machine. Translate source posts from `_posts/` with
`posts:translate`. Fetch the English project documentation first when using
`docs:translate`. The download and translation are separate steps. Translations
are written to `docs/pt-br/<project>/`. Existing files are skipped unless you
pass `--force`. The command reports failed files at the end so you can rerun it
to fill the gaps.

```sh
bundle exec rawfeed posts:translate -a codex -m gpt-6-luna -e low
bundle exec rawfeed docs:translate -a codex -m gpt-6-luna -e low -p rawfeed-astro
bundle exec rawfeed posts:translate --help
bundle exec rawfeed docs:translate --help
```

| Option | Purpose |
| --- | --- |
| `-a`, `--agent` | Required. Choose `codex`, `claude`, or `opencode`. |
| `-p`, `--project` | Required for `docs:translate`. Choose `rawfeed-astro`, `rawfeed-hugo`, `rawfeed-jekyll` or `rawfeed-11ty`. |
| `-m`, `--model` | Select a model available to the chosen agent. |
| `-e`, `--effort` | Choose `low`, `medium`, or `high` with Codex or Claude. For OpenCode, omit this option. |
| `--force` | Regenerate existing translations for the selected project. Review the resulting diff before committing. |

### Find a model

```sh
bundle exec rawfeed ai -a codex --models
bundle exec rawfeed ai -a claude --models
bundle exec rawfeed ai --agent opencode --models
bundle exec rawfeed ai --help
```

Copy a model identifier from the output and pass it to `--model` on either translation command
with the same agent. Codex and OpenCode query their installed CLIs. OpenCode uses
`provider/model` identifiers from its configured providers. Claude Code prints
common aliases. Run `/model` in an interactive Claude Code session to see the
models available to your account.

### Regenerate translations

Omit the model and effort options to use the agent's defaults. For example, to
regenerate the Jekyll translations with a different model or effort:

```sh
bundle exec rawfeed docs:translate -a claude -p rawfeed-jekyll -m haiku -e medium --force
```

The command sends the English Markdown and the [translation skill](tools/skills/docs-translation/SKILL.md)
to the selected agent. Posts are saved in `_posts/pt-br/` with the same filenames
and linked to their English posts by URL. Documentation is saved in
`docs/pt-br/<project>/`. Both commands skip existing files by default. Review the translated
text, code blocks, and links before committing. Preview the result with
`npm run serve` and open `/pt-br/blog/` or `/pt-br/<project>/docs/`. The site matches documentation translations
by their original Markdown paths.

## Deployment

GitHub Actions syncs the English docs and builds the site on pushes to main,
documentation dispatch events, the daily schedule, and manual runs.
It publishes the checked-in translations without invoking an AI agent.
