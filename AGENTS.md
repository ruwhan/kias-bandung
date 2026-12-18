# Coding agent guidelines

## Project context

- This is a Jekyll static site for Majlis. The default interface language is Bahasa Indonesia (`lang: id` in `_config.yml`); UI strings live in `_data/i18n.yml`.
- Read `README.md` and `CONTRIBUTING.md` before changing content or templates.
- Preserve unrelated work. Do not commit, push, or deploy unless the user explicitly asks.
- For ordinary content updates, create or edit content files and assets; do not edit layouts or templates.
- Never invent dates, times, speakers, venues, prices, links, or registration details. Preserve source facts and record uncertainties in the final report.

## Validation

Run these after content or template changes:

```sh
bundle exec ruby scripts/validate_content.rb
bundle exec jekyll build
bundle exec ruby scripts/validate_content.rb --links-only
```

- Treat validator errors as blocking; report warnings and the actual command output.
- Rebuild before checking links or committing.

## Lighthouse and performance testing

**Lighthouse MUST be tested against a production build, never against the development or LiveReload server.**

Do not run Lighthouse against `bundle exec jekyll serve`, `--livereload`, port `4001`, or any dev URL. Those servers inject `livereload.js` and a WebSocket, lack production compression/cache headers, and produce misleading performance, caching, and bfcache results.

Use this workflow instead:

1. Build the production site and verify it contains no LiveReload artifacts:

   ```sh
   JEKYLL_ENV=production bundle exec jekyll build
   ! grep -RqiE 'livereload|35730' _site
   ```

   The command must exit successfully (no output from grep). If LiveReload is found, stop: do not audit that output; rebuild `_site` and serve it directly.

2. Serve the generated `_site/` directory with a plain static server that does not inject scripts or WebSockets and never enables LiveReload, ideally with compression enabled. For example:

   ```sh
   npx serve _site -l 4173
   ```

   Do not use `--livereload` for this server, and do not proxy or forward port `35730`.

   A deployment preview or a platform with production-like compression/cache headers is even better for final measurements.

3. Run Lighthouse against the production URL (mobile is the default and the baseline):

   ```sh
   CHROME_PATH="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
     npx --yes lighthouse@12 http://127.0.0.1:4173/ \
     --only-categories=performance,accessibility,best-practices,seo \
     --output=json --output=html --output-path=/tmp/lighthouse-home
   ```

4. Test at least:
   - `/` (home)
   - `/events/` (event listing)
   - `/events/<slug>/` (event detail with poster)
   - `/speakers/`

5. In the report, include:
   - the URL tested
   - that it was served from `_site/` after a production build (`JEKYLL_ENV=production`)
   - the Lighthouse version, form factor (mobile/desktop), and scores
   - remaining issues, clearly separating real production issues from local-server artifacts

If a dev server is the only server available, rebuild `_site` and serve it separately for Lighthouse; do not report dev-server scores as production Lighthouse results.

Confirm the audited page has no LiveReload client:

```sh
curl -s http://127.0.0.1:4173/ | grep -iE 'livereload|35730' && echo 'FAIL: LiveReload detected'
```

The grep must return no matches. Note that the production `_site/` build never includes LiveReload; only `jekyll serve --livereload` injects it.
