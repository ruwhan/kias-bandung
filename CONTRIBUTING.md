# Publishing guide

This guide is written for editors and for AI assistants using OpenCode or DeepSeek.
Read the [README](README.md) first for the architecture and local setup.

## Ground rules

1. Add or edit content files; do not edit templates to publish an ordinary event.
2. Never invent a date, time, venue, speaker, price, link, or registration detail.
3. Use `scheduled`, `postponed`, or `cancelled` as the stored status. Other states
   are computed at build time.
4. Use an IANA timezone and 24-hour times. Do not convert an event to the reader's
   local timezone.
5. Run the validator after every content change.
6. Do not commit, push, or deploy unless explicitly asked.

## Preview locally

```sh
bundle install
bundle exec jekyll serve
```

Open <http://localhost:4000>. Restart the server after editing `_config.yml` or
`_plugins/`.

## Add an event

1. Place the poster in `assets/posters/`. Use a descriptive, stable filename and a
   2:3 image (for example 800 × 1200). PNG or WebP is recommended. Keep the original
   licensed artwork; do not hotlink social media images.
2. Create `_events/<slug>.md`, where `<slug>` is lowercase, unique, and stable.
3. Fill in the front matter and write the description in Markdown.

```yaml
---
title: "The Names of Allah: Living the Ninety-Nine"
summary: "A lecture on knowing the divine names and living their meaning."
date: 2026-11-14                 # YYYY-MM-DD, local to the event timezone
start_time: "19:30"
end_time: "21:00"                # optional
timezone: "Asia/Jakarta"         # IANA timezone
status: scheduled                # scheduled | postponed | cancelled
category: lecture                # id from _data/categories.yml
format: in_person                # in_person | online | hybrid
poster: /assets/posters/names-of-allah.png
poster_alt: "Gold geometric star on a deep green poster."
venue:
  name: Al-Amanah Hall
  address: 12 Garden Walk, Jakarta
  maps_url:                      # optional verified Google Maps/directions URL
speakers:
  - ibrahim-salim                # ref from _speakers/
series: names-of-allah           # optional ref from _series/
registration_url:                # optional http(s) or mailto
livestream_url:                  # optional http(s)
recording_url:                   # optional http(s), normally for past events
online_note:                     # optional access note for online/hybrid events
featured: false                  # one featured event is used in the hero
tags:
  - names of allah
agenda:                          # optional
  - time: "19:00"
    title: Doors open
  - time: "19:30"
    title: The lecture
---

Write the description here. The first paragraph may be used as a fallback summary
in feeds and structured data.
```

### Field notes

| Field | Required | Notes |
| --- | --- | --- |
| `title` | yes | Real HTML text, not baked into the poster |
| `summary` | recommended | Used on cards, the hero, and feeds |
| `date` | yes | Date only; the time lives in `start_time` |
| `start_time` | yes | 24-hour `HH:MM` |
| `end_time` | optional | Omit if unknown; the event completes at its start |
| `end_date` | optional | For multi-day events; if omitted, the event ends on `date` |
| `timezone` | yes | IANA, e.g. `Asia/Jakarta`, `Europe/London` |
| `status` | yes | `scheduled`, `postponed`, or `cancelled` |
| `category` | yes | Id from `_data/categories.yml` |
| `format` | yes | `in_person`, `online`, or `hybrid` |
| `poster` | recommended | Local `/assets/...` path; a fallback is used if absent |
| `poster_2x` | optional | Higher-resolution local `/assets/...` path, served as `2x` in the image `srcset` |
| `share_image` | optional | Social preview image (1200×630 JPEG/PNG recommended). If omitted, `/assets/share/<slug>.jpg` is used when present, otherwise the poster |
| `poster_alt` | required with a poster | Describe the artwork, not the event |
| `venue` | in person / hybrid | `name` and `address`; `maps_url` optional |
| `speakers` | optional | Array of refs from `_speakers/` |
| `series` | optional | Ref from `_series/` |
| `registration_url` | optional | `https://...` or `mailto:...` |
| `livestream_url` | optional | `https://...` |
| `recording_url` | optional | `https://...`; normally for completed events |
| `online_note` | online / hybrid | How access is delivered |
| `featured` | optional | The hero uses the first featured active event |
| `agenda` | optional | Array of `{ time, title }` entries |
| `tags` | optional | Short labels for the detail page |
| `demo` | optional | Marks fictional sample content in the UI |

### Online and hybrid events

- **Online:** provide `online_note`, `registration_url`, or `livestream_url`.
- **Hybrid:** provide the physical venue and the online access note or link.
- Never add a fake meeting link. Register-by-email is acceptable when that inbox is
  real and monitored.

## Update or cancel an event

- **Correct a detail:** edit the same file. Do not create a second event.
- **Reschedule:** update `date`, `start_time`, `end_time`, and `end_date` as needed.
  If the change is significant, add `status: postponed` until the new date is
  confirmed, then set it back to `scheduled`.
- **Cancel:** set `status: cancelled`, keep the file and poster, and remove or ignore
  any registration link. The event moves to the archive view and all active calls to
  action are suppressed.
- **Add a recording:** for a completed event, set `recording_url` to a real,
  accessible URL.

Status changes require a rebuild and redeploy because the site is static.

## Add a speaker

Create `_speakers/<ref>.md`:

```yaml
---
ref: ibrahim-salim
title: Ustadh Ibrahim Salim
role: Teacher
focus: Qur'an, seerah, and community study
initials: IS
bio: >-
  A short, verified biography. Do not infer credentials or affiliations.
website:                       # optional, verified
portrait:                      # optional local /assets/... image
demo: false
---

Optional longer biography in Markdown.
```

The `ref` must match the filename. Events reference it in their `speakers` array.
Only publish a profile with the speaker's agreement and verified details.

## Add a series

Create `_series/<ref>.md`:

```yaml
---
ref: names-of-allah
title: The Names of Allah
description: >-
  A lecture series on knowing the divine names and letting them shape life.
artwork: /assets/posters/names-of-allah.png
artwork_alt: "Gold star on a deep green field."
demo: false
---

Longer introduction in Markdown.
```

Events join the series with `series: names-of-allah`. The series page collects its
upcoming and past events automatically.

## Maintain recurring classes

Create `_classes/<ref>.md`. Classes are displayed on `/schedule/` and do not get
individual pages.

```yaml
---
ref: weekly-tafsir
title: Weekly Tafsir
teacher: ibrahim-salim
description: A weekly verse-by-verse reading.
day: Tuesday
day_order: 2                   # Monday = 1 … Sunday = 7
start_time: "19:30"
end_time: "21:00"
timezone: "Asia/Jakarta"
format: in_person
venue:
  name: Al-Amanah Hall
  address: 12 Garden Walk, Jakarta
recurrence: Every Tuesday
start_date: 2026-09-01
end_date:
exceptions:
  - date: 2026-12-29
    note: Year-end break — no class.
demo: false
---

Optional notes in Markdown.
```

- `recurrence` is human-readable text; the site does not generate future event files.
- `end_time` is optional; omit it when a class runs until finished and the card will show the localized “until finish” label.
- List temporary cancellations in `exceptions`. Remove them when they pass.
- For online classes, use `format: online` and an `online_note`.

## Validate

```sh
bundle exec ruby scripts/validate_content.rb
```

The checker validates required fields, dates and 24-hour times, supported statuses
and formats, IANA timezones, end-time consistency, venue/online details, local
poster and artwork files, speaker/series/class references, URL syntax, and possible
duplicates.

After building, check internal links:

```sh
bundle exec jekyll build
bundle exec ruby scripts/validate_content.rb --links-only
```

- **ERROR** blocks publication.
- **WARN** needs editorial review but does not stop the build.

The validator never edits content.

## Deploy

Pushes to `main` run `.github/workflows/pages.yml`, which validates, builds, checks
links, and deploys the artifact to GitHub Pages. Pull requests run
`.github/workflows/ci.yml` and never deploy.

One-time repository configuration:

- **Settings → Pages → Source:** GitHub Actions.
- Replace `url` in `_config.yml` with the final origin.
- Ensure the workflow has `pages: write` and `id-token: write` (already set in the
  workflow).

If you use a project path (`https://USERNAME.github.io/repository/`), the workflow
passes `base_path` to Jekyll. For a local build under a subpath, use
`bundle exec jekyll build --baseurl /repository` and pass the same value to the link
checker.

## Lighthouse and performance checks

Run Lighthouse against a **production build** served from `_site/`, never against
the Jekyll development/LiveReload server (`bundle exec jekyll serve`). The dev
server injects `livereload.js` and a WebSocket, and does not provide production
compression or cache headers, which distorts Lighthouse results.

```sh
JEKYLL_ENV=production bundle exec jekyll build
! grep -RqiE 'livereload|35730' _site
npx serve _site -l 4173
```

The `_site` output must contain no LiveReload script or WebSocket references; do
not serve it with `--livereload`. Verify the served page before auditing:

```sh
curl -s http://127.0.0.1:4173/ | grep -iE 'livereload|35730' && echo 'FAIL: LiveReload detected'
```

Then run Lighthouse against the static server (or a real deployment preview),
for example:

```sh
CHROME_PATH="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
  npx --yes lighthouse@12 http://127.0.0.1:4173/ \
  --only-categories=performance,accessibility,best-practices,seo
```

Check at least the home page, `/events/`, an event detail page, and `/speakers/`.
Record the URL, Lighthouse version, form factor, and scores in the report.

## AI-assisted publishing with OpenCode or DeepSeek

Use a prompt like:

> Create an event from the attached announcement. Extract the title, date, time,
> timezone, venue, speakers, registration details, and description. Add the poster
> to `assets/posters/` with a stable slug. Create `_events/<slug>.md` using the
> existing schema. Reuse existing speaker and series refs where they are confirmed.
> Run `bundle exec ruby scripts/validate_content.rb`. Show me the files created or
> modified and list every fact that is missing, ambiguous, or unverified. Do not
> commit or push.

Rules for the assistant:

1. Extract only what the source supports. Preserve the meaning of titles and
   descriptions.
2. Normalize dates, times, and metadata, but do not change facts.
3. Search existing speaker and series refs before creating new ones.
4. If this is a correction or reschedule, update the existing event rather than
   creating a duplicate.
5. Record missing or uncertain fields in the report; do not fill them with plausible
   guesses.
6. Run the validator and report its actual output.
7. Never edit layouts to publish an event.
8. Never commit, push, or deploy without explicit instruction.

A good final report lists: content files created/modified, poster assets added,
validation result, unresolved questions, and the preview command.

## File checklist for a new event

- [ ] `_events/<slug>.md` with valid front matter and Markdown body
- [ ] Poster in `assets/posters/` (if available)
- [ ] Speaker refs added or reused
- [ ] Series ref correct, if applicable
- [ ] `bundle exec ruby scripts/validate_content.rb` passes
- [ ] Local preview checked at desktop and mobile widths
- [ ] No secrets, invented facts, or unverified links
