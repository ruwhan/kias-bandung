# Majlis

An editorial Jekyll site for publishing one community's Islamic lectures, classes,
seminars, and gatherings. It is a static publication, not a platform: no database,
accounts, ticketing, or application server.

The repository currently ships with **fictional demo content** and a visible preview
notice. Replace the sample events, speakers, venue, and contact details before
publishing, then set `demo_mode: false` in `_config.yml`.

## Run locally

```sh
bundle install
bundle exec jekyll serve
```

Open <http://localhost:4000>. Most changes reload automatically; restart after
editing `_config.yml` or files in `_plugins/`.

## Languages (i18n)

The site defaults to Bahasa Indonesia (`lang: id` in `_config.yml`). Interface
strings and date names live in `_data/i18n.yml` for both `id` and `en`. Templates
use the `t` and `ldate` Liquid filters from `_plugins/i18n.rb`; set `lang: en` in
`_config.yml` to switch the interface and dates to English. Content files remain
in the language they are authored in.

## Lighthouse checks

Test Lighthouse against a production build served from `_site/`, not the
development/LiveReload server:

```sh
JEKYLL_ENV=production bundle exec jekyll build
npx serve _site -l 4173
```

See `AGENTS.md` and `CONTRIBUTING.md` for the full checklist.

## Content model

| Path | Purpose |
| --- | --- |
| `_events/*.md` | One-off events, each with its own URL at `/events/<filename>/` |
| `_speakers/*.md` | Speaker profiles at `/speakers/<filename>/` |
| `_series/*.md` | Multi-part series at `/series/<filename>/` |
| `_classes/*.md` | Recurring classes shown on `/schedule/` (no individual pages) |
| `_data/organization.yml` | Name, tagline, contact, venue, social links |
| `_data/navigation.yml` | Header and footer navigation |
| `_data/categories.yml` | Event category labels |
| `_data/formats.yml` | In-person, online, hybrid labels |
| `assets/posters/` | Locally hosted event artwork (2:3) |
| `scripts/validate_content.rb` | Content and internal-link checks |

The event filename is its stable slug. Speaker, series, and class filenames are
used as their reference keys; the `ref` field must match the filename.

## Lifecycle and timezones

Events store a local date, start/end time, and an IANA timezone. A small build
plugin (`_plugins/event_lifecycle.rb`) computes the actual instant so sorting,
upcoming/past lists, and notices are timezone-aware.

Stored `status` values are `scheduled`, `postponed`, and `cancelled`. The states
`upcoming`, `ongoing`, and `completed` are derived from the date and time at build
time. Postponed and cancelled override the date-based state. If an event has no
end time or end date, it is treated as completed once it starts.

Because Jekyll builds a static site, status changes appear only after a new build
and deployment.

## Validate

```sh
bundle exec ruby scripts/validate_content.rb
bundle exec jekyll build
bundle exec ruby scripts/validate_content.rb --links-only
```

Content errors block publication; warnings need editorial review. The link check
runs against the built `_site/` output. To check a GitHub Pages project path:

```sh
bundle exec jekyll build --baseurl /repository-name
bundle exec ruby scripts/validate_content.rb --links-only --baseurl /repository-name
```

## Publish an event

1. Add a 2:3 poster to `assets/posters/` (PNG or WebP recommended).
2. Create `_events/your-event-slug.md` following the schema in
   [CONTRIBUTING.md](CONTRIBUTING.md).
3. Run the validator and preview locally.
4. Commit and push when ready — the deployment workflow does the rest.

Never edit a layout just to publish an ordinary event.

## Deploy to GitHub Pages

The site uses a custom Jekyll plugin, so it must be built with GitHub Actions rather
than GitHub Pages' built-in Jekyll pipeline.

1. Push the repository to GitHub.
2. In **Settings → Pages**, set **Source** to **GitHub Actions**.
3. Update `url` in `_config.yml` to the final origin, for example
   `https://USERNAME.github.io`. The workflow supplies the project `baseurl`
   automatically through `actions/configure-pages`.
4. Run the **Build and deploy** workflow on `main` (or push to it).

Workflow files:

- `.github/workflows/pages.yml` — validates, builds, checks links, deploys on `main`.
- `.github/workflows/ci.yml` — validates and builds pull requests without deploying.

The placeholder `https://majlis.example.org` is deliberately reserved for
documentation and must be replaced before going live. If you use a custom domain,
set both `url` and `baseurl` appropriately and configure the domain in GitHub Pages.

## Design and technical notes

- Dark editorial identity, poster-led grids, Fraunces + Plus Jakarta Sans.
- No frontend framework, no bundler, no database. One small vanilla JavaScript file
  enhances navigation, search, filtering, and tabs; all events remain readable
  without JavaScript.
- Posters are local raster files generated from original SVG sources in the same
  folder. Replace the demo artwork with licensed real posters.
- Google Fonts is the only external runtime request. Self-host the two families if
  you need a fully offline or privacy-isolated build.
- Search and filters are client-side and never send queries anywhere.
- Registration, livestream, recording, and directions links are rendered only when
  supplied. The site does not process payments or form submissions.

## Known limits

- No CMS, user accounts, or ticket inventory.
- No automatic conversion of recurrent classes into individual event files.
- Event status is refreshed only when the site is rebuilt.
- Demo content is fictional and must be replaced before publishing.

## More detail

See [CONTRIBUTING.md](CONTRIBUTING.md) for the full publishing workflow, schemas,
validation rules, and an OpenCode/DeepSeek prompt template.
