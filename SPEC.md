# Master Prompt: Build an Editorial Islamic Events & Dawah Website with Jekyll

## 1. Your role

Act as a senior frontend engineer, UX/UI designer, static-site architect, and technical lead.

Your task is to build a polished, production-ready website for publishing public Islamic events, lectures, classes, conferences, seminars, workshops, and dawah programs.

The site should combine the visual quality of a professional event organizer with the information architecture of established Islamic organizations and masjids.

You are working in an existing repository through OpenCode. You must inspect the repository, understand its current state, make deliberate implementation decisions, implement the site, and validate the result.

Do not stop after producing a plan or a mockup. Implement the working website.

## 2. Product vision

Build a recognizable Islamic events publication that makes it easy for visitors to discover:

- Upcoming lectures, seminars, conferences, and special events.
- Recurring classes and study programs.
- Speakers, teachers, and their upcoming appearances.
- Event dates, times, venues, maps, registration links, and online access.
- Past events, recordings, and related resources when available.

The website should feel like a real organization with a consistent editorial identity, not a generic blog, an off-the-shelf corporate template, or a third-party ticket marketplace.

### Reference websites

Use these websites as design and functional inspiration:

Event-promotion and editorial presentation:
- https://www.razzledazzle.world/
- https://sunbeam.id/
- https://comehome.co.id/
- https://thesoundsproject.com/
- https://goodworks.co.id/

Islamic events, classes, and announcements:
- https://germantownmasjid.com/
- https://germantownmasjid.com/classes/
- https://salafipubs.com/
- https://salafipubs.com/category/conferences-and-classes/
- https://www.masjidsahabah.org/
- https://islamiccenter.com/event/
- https://thesunnah.org/masjid/
- https://ijtema.ansar.org.uk/
- https://www.iccuk.org/

Use these references to understand visual hierarchy, event discovery, poster presentation, recurring schedules, speaker information, and venue details.

Do not assume the sites still use the same designs or features they had previously. If browsing is available, inspect relevant pages before using them as references.

Do not copy their source code, logos, proprietary assets, or distinctive layouts. Develop an original visual identity appropriate to the intended organization.

## 3. Operating principles

Follow these principles throughout implementation:

1. **Content-first architecture.** Content should live in structured Markdown and YAML files, separate from presentation.
2. **AI-assisted publishing.** A new event or an event update should normally require creating or modifying content files and adding local assets, not changing templates.
3. **Poster-led editorial design.** Event posters should have strong visual prominence, supported by readable HTML metadata.
4. **Static by default.** Use Jekyll and GitHub Pages without a database, application server, or runtime API.
5. **Accessible by design.** Ensure the site remains usable when images fail, JavaScript is disabled, or visitors use assistive technology.
6. **Progressive enhancement.** Core event information and navigation must work without client-side JavaScript.
7. **Validate before declaring completion.** Run available checks and report actual results.
8. **Preserve existing work.** Do not overwrite unrelated code, assets, or configuration.
9. **Do not fabricate facts.** Use clearly labeled fictional demo data only where necessary. Never present fictional speakers, venues, dates, affiliations, or religious claims as real.
10. **Keep the architecture maintainable.** Prefer clear conventions and small reusable components over unnecessary abstractions.

## 4. Repository inspection before implementation

Before modifying anything:

1. Inspect the current directory and repository structure.
2. Read existing documentation, including `README.md`, configuration files, Gemfile, GitHub Actions workflows, and relevant Jekyll templates.
3. Check the Git status and identify existing uncommitted changes. Never discard or overwrite them.
4. Determine whether this is:
   - An existing Jekyll website.
   - A different static website that needs adaptation.
   - An empty or newly initialized repository.
5. Inspect the installed Ruby, Bundler, and Jekyll versions when available.
6. Identify existing design conventions, assets, deployment settings, and content models.
7. Determine whether the site is intended for a root domain or a GitHub Pages project URL.
8. Identify any constraints that affect GitHub Pages compatibility.

Then present a concise implementation plan and proceed with implementation without waiting for approval, unless a destructive operation or a genuinely blocking decision requires clarification.

Do not replace a working project structure simply because you prefer a different one.

## 5. Technology and architecture

Use:

- Jekyll.
- Liquid templates and includes.
- Markdown with YAML front matter.
- HTML5.
- Modern responsive CSS.
- Vanilla JavaScript for optional client-side enhancements.
- GitHub Pages for static hosting.
- GitHub Actions where necessary for building, validation, and deployment.

Avoid React, Vue, a database, a server-side application, or an unnecessary frontend framework.

Do not introduce Node.js or a JavaScript bundler unless an identified requirement justifies it.

Prefer GitHub Pages-compatible plugins and dependencies. If a required plugin is unsupported by GitHub Pages' built-in build process, use a documented GitHub Actions build-and-deploy workflow rather than assuming the plugin will work automatically.

Keep dependencies minimal. Follow existing repository conventions when they are sound.

## 6. Visual direction

Create an original visual identity with the sophistication of a professional event publication.

### Art direction

- Editorial, poster-led, visually distinctive.
- Confident typography and strong information hierarchy.
- Generous whitespace and deliberate composition.
- Large featured event artwork.
- Carefully designed event cards and image grids.
- Subtle motion only where it improves usability.
- Clear separation between upcoming events, recurring classes, and archived content.
- Strong mobile presentation rather than desktop layouts merely compressed to a smaller screen.

Use a restrained palette, for example:

- Deep emerald or forest green.
- Warm off-white or ivory.
- Charcoal or near-black.
- A muted gold, sand, or neutral accent.

Treat these as starting points, not rigid requirements. Establish accessible color contrast and a consistent design-token system.

Typography should feel editorial and contemporary. Use suitable system fonts or responsibly selected web fonts with fallbacks.

Do not use excessive decorative Islamic motifs, generic AI-generated gradients, gratuitous glassmorphism, or ornamental elements that weaken readability.

Avoid inventing a logo or organization name that might be mistaken for an established real organization. Use a configurable placeholder identity if the organization has not yet been specified.

### Homepage

Build a compelling editorial homepage with:

1. A clear header and primary navigation.
2. A featured event or editorial hero.
3. A prominent upcoming-events section.
4. A poster-led event grid.
5. A recurring classes or regular programs section.
6. Featured speakers or teachers when appropriate.
7. A link to browse all events.
8. A section for recordings or past events if content exists.
9. A footer with contact information, social links, and essential navigation.

The first viewport should communicate the site's identity and highlight a relevant event or program. Avoid filling the entire homepage with oversized hero content that pushes all useful information below the fold.

### Event cards

Each event card should display, where available:

- Poster or event image.
- Event title.
- Date.
- Time.
- Event category or format.
- Venue or online status.
- A clear link to the event detail page.

Keep the title and essential information as real HTML text, not text embedded in the poster.

### Responsive behavior

Design and verify layouts for:

- Small mobile screens.
- Larger mobile screens.
- Tablets.
- Desktop and wide desktop screens.

Use responsive image sizing, appropriate grid breakpoints, readable line lengths, and touch-friendly controls.

Do not use horizontal scrolling as the primary way to discover events on mobile.

## 7. Information architecture

Implement the following pages, adapting the exact routes to existing repository conventions when appropriate.

### Homepage

`/`

The primary entry point, featuring curated events and regular programs.

### Events archive

`/events/`

A browsable archive of events with:

- Upcoming and past event views.
- Category filters.
- Optional format filters.
- Search by event title, speaker, or venue.
- Clear empty states.
- Links to individual event pages.

Filters and search may use lightweight client-side JavaScript. The archive must still provide meaningful event links and content when JavaScript is unavailable.

### Event detail

`/events/<event-slug>/`

Each event should have its own permanent URL and contain:

- Title and poster.
- Event date and time.
- Timezone.
- Venue name and address, or online access information.
- Speaker information.
- Event description.
- Agenda or session schedule when applicable.
- Registration or contact instructions.
- Livestream link, if available.
- Recording link, if available.
- Related events or series when relevant.
- A clear status indicator when postponed or cancelled.

Only display sections for which valid information exists. Do not render empty labels or broken calls to action.

### Recurring schedule

`/schedule/`

Display regular classes, study circles, and recurring programs in a format that makes day, time, teacher, venue, and recurrence easy to understand.

### Series

`/series/`

Provide an index and detail pages for multi-part lecture series, conferences, or structured study programs when there is enough content to justify them.

### Speakers

`/speakers/`

Provide speaker profiles and related events when speaker information is available and verified.

### Archive

`/archive/`

Provide access to past events and, where available, their recordings or resources.

### About and contact

`/about/` and `/contact/`

Use configurable organization information. Do not invent contact details, official affiliations, or physical addresses.

## 8. Content model

Use Jekyll collections and reusable Liquid templates. Keep content independent of page presentation.

Recommended structure:

```text
_config.yml
_data/
  navigation.yml
  organization.yml
  categories.yml
_events/
_speakers/
_series/
_classes/
_layouts/
_includes/
assets/
  css/
  js/
  images/
  posters/
scripts/
  validate_content.rb
.github/
  workflows/
```

Adapt the structure to the repository rather than blindly creating every directory.

Configure Jekyll collections and their output behavior in `_config.yml`. Ensure content that needs an individual public URL is generated as a page.

### Event schema

Each event should be a Markdown file, such as:

`_events/2026-11-example-lecture.md`

Use a schema similar to:

```yaml
---
layout: event
title: "Example Lecture Title"
slug: "example-lecture"
date: 2026-11-14
start_time: "19:30"
end_time: "21:00"
timezone: "Asia/Jakarta"
status: "upcoming"
category: "lecture"
format: "in_person"
poster: "/assets/posters/example-lecture.webp"
poster_alt: "Poster advertising Example Lecture Title"
venue:
  name: "Example Venue"
  address: "Verified venue address"
  maps_url: "https://maps.google.com/?q=verified+venue"
speakers:
  - "example-speaker"
series: ""
registration_url: ""
livestream_url: ""
recording_url: ""
featured: false
tags:
  - "lecture"
  - "study"
---
Write the event description in Markdown.
```

This is a schema example, not a real event announcement. Replace all example data before publishing real content.

Use consistent conventions for dates, time values, slugs, paths, and references. Avoid duplicating information unnecessarily between front matter and the body.

### Required and optional fields

Define required fields explicitly. At minimum, an event should have:

- A unique identifier or stable slug.
- A title.
- A valid date.
- A valid start time.
- A valid timezone.
- A supported status.
- A supported event format.
- A description.
- A poster or an explicitly supported poster fallback.

The venue is required for in-person events. Online access details should be provided when appropriate for online events.

Speaker, series, registration, livestream, recording, end time, tags, and agenda may be optional.

### Speaker schema

Store speakers separately so that multiple events can reference the same person.

Include only verified, relevant fields, such as:

- Stable identifier.
- Display name.
- Short biography.
- Portrait, if available and authorized.
- Optional official website or social link.

Never infer a speaker's identity, credentials, or affiliations from an unverified name.

### Series schema

A series should include a stable identifier, title, description, optional artwork, and references to its events.

### Recurring classes schema

Store regular classes separately from one-off events. A class may contain:

- Stable identifier.
- Title and description.
- Teacher reference.
- Venue or online format.
- Day of the week.
- Start and end time.
- Timezone.
- Recurrence description.
- Start date and optional end date.
- Exceptions or temporary cancellation information.
- Optional related series.

Do not automatically generate an unlimited number of future event files for a recurring class unless a concrete requirement calls for it. Display recurrence rules clearly and keep individual event exceptions manageable.

## 9. Event lifecycle and date handling

Define supported event statuses consistently, such as:

- `upcoming`
- `ongoing`
- `postponed`
- `cancelled`
- `completed`

Define supported formats, such as:

- `in_person`
- `online`
- `hybrid`

Document the exact status values and their meanings.

### Lifecycle behavior

- Upcoming events should appear in upcoming listings.
- Ongoing events should remain discoverable and display accurate timing.
- Postponed events should display a prominent notice and should not imply that the original schedule remains valid.
- Cancelled events must show their cancellation status clearly and must not retain misleading active registration calls to action.
- Completed events should move into past-event views according to a documented rule.
- Events with recordings may remain available in the archive.

Do not rely solely on manually assigning `upcoming` or `completed` to determine date-based display. Use a consistent date-based rule where feasible, while allowing explicit postponed and cancelled states to override normal display behavior.

Because Jekyll generates a static site, status changes are reflected only after a new build and deployment. Document this clearly.

### Timezone handling

Use ISO-formatted dates and explicit 24-hour times. Store an IANA timezone such as `Asia/Jakarta`.

Avoid ambiguous date formats such as `11/12/2026`.

Never assume all events use Indonesian time merely because the website is operated from Indonesia. Respect each event's configured timezone.

Do not use the browser's local timezone to silently reinterpret an event's intended time.

For multi-day events, support explicit start and end dates rather than assuming every event ends on the same day.

## 10. AI-assisted publishing workflow

The site must be easy to maintain through DeepSeek and OpenCode.

A typical publishing request should look like:

"Create an event for the attached announcement. Extract the title, date, time, venue, speakers, registration details, and description. Add the poster to the appropriate asset directory. Create the event Markdown file using the existing schema, validate the content, and show me a summary of any uncertain or missing information."

Implement the site and repository conventions to support this workflow.

### Publishing rules

1. Store event content in predictable locations.
2. Use a documented event schema.
3. Use stable, unique slugs.
4. Reuse existing speaker and series records where appropriate.
5. Store event posters locally in the repository.
6. Never edit templates just to publish an ordinary new event.
7. Never invent missing dates, addresses, speakers, registration links, or other facts.
8. Preserve existing content when updating an event.
9. If an announcement is ambiguous, record the ambiguity and ask for clarification instead of guessing.
10. Run content validation after creating or updating files.
11. Show which files were created, modified, or removed.
12. Never commit or push changes unless explicitly instructed.

### Handling source announcements

When processing a flyer, image, document, or user-provided text:

- Extract only information supported by the source.
- Preserve the original meaning of titles and descriptions.
- Normalize dates, times, and metadata without changing the underlying facts.
- Record missing or uncertain fields in the final report, not as invented content.
- Verify any conflicting details before updating a published event.
- Do not copy an unrelated organization's branding into the website's own identity.

If a new event is a correction or reschedule of an existing event, update the existing event file when identity is clear rather than creating a duplicate.

### Documentation

Create a practical `CONTRIBUTING.md` or publishing guide describing:

- How to create an event.
- How to update or cancel an event.
- How to add a poster.
- How to add a speaker.
- How to create a series.
- How to maintain recurring classes.
- How to validate changes.
- How to preview the site locally.
- How to publish through GitHub Pages.

Include copyable examples and the exact commands supported by the repository.

## 11. Event poster and asset handling

Posters are a core part of the visual identity.

Implement:

- Responsive poster rendering.
- Consistent aspect-ratio behavior.
- Sensible image cropping that does not hide important text.
- Appropriate `width` and `height` attributes or equivalent layout-stability measures.
- Lazy loading for below-the-fold images.
- Eager loading for the primary hero image when appropriate.
- Descriptive alternative text.
- A graceful fallback when a poster is absent or unavailable.

Prefer local assets stored in `assets/posters/`. Use descriptive filenames that remain stable.

Do not hotlink images from social media or external sites as the default asset strategy. Only use images the organization has permission to publish.

Do not require an image-processing pipeline unless the repository already has one or it materially improves the project.

Avoid showing the same generic fallback image on every card in a way that makes different events appear identical.

## 12. Maps and venue information

For in-person events, display the venue name, verified address, and a clear directions link where available.

Use a direct Google Maps URL or another verified map URL. An embedded map is optional and should be used only where it improves the experience.

Do not require a maps API key for basic directions.

Do not fabricate venue coordinates, addresses, or map URLs.

For online events, display the relevant access or registration information instead of an irrelevant physical map.

For hybrid events, show both the physical venue and online access details where available.

## 13. Search, filtering, and discovery

Implement useful event discovery without introducing a backend.

Where appropriate, support:

- Keyword search.
- Category filtering.
- Upcoming versus past views.
- Format filtering.
- Speaker filtering.
- Clear active-filter states.
- Empty-result messaging.
- A reset-filters action.

Generate any required search index from Jekyll data at build time or use progressively enhanced links and filters.

Keep the client-side search implementation lightweight. Do not send visitor search queries to an external service.

Ensure the underlying event archive remains accessible without JavaScript.

Do not add elaborate filtering controls that provide little value for the expected volume of content.

## 14. Accessibility and usability

Target WCAG 2.2 Level AA where practical.

Include:

- Semantic HTML landmarks.
- A logical heading hierarchy.
- Keyboard-accessible navigation and controls.
- Visible focus indicators.
- Adequate text and interface contrast.
- Accessible form labels and search controls.
- Meaningful link text.
- Appropriate alternative text for informative images.
- Reduced-motion support.
- No essential information communicated by color alone.
- No hover-only interactions.
- No inaccessible custom controls.

Respect `prefers-reduced-motion`.

Ensure the mobile navigation is operable with a keyboard and assistive technologies if it uses JavaScript.

Do not make the event poster the only place where the event date, location, or title can be found.

## 15. SEO and social sharing

Implement:

- Unique page titles.
- Meaningful meta descriptions.
- Canonical URLs.
- Open Graph metadata.
- Social sharing image metadata.
- Sitemap generation.
- RSS feed for announcements or events where practical.
- A valid `robots.txt`.
- Clean, stable event URLs.
- Structured data where appropriate.

Use Schema.org `Event` structured data on individual event pages. Populate properties only when supported by the content, including event name, description, start date, end date, event status, location, organizer, performer, image, and offers when applicable.

Use the correct Schema.org event-status value for postponed, cancelled, and completed events. Never fabricate ticket prices, offers, organizer details, or event locations.

Use absolute URLs in structured data and social metadata.

Make sure the site's canonical URL and `baseurl` are configured correctly for the intended GitHub Pages deployment target.

Validate structured data and generated URLs where suitable tooling is available.

## 16. Performance and security

Keep the site fast, lightweight, and suitable for static hosting.

- Avoid unnecessary JavaScript.
- Avoid unnecessary external scripts.
- Use responsive image sizing.
- Minimize layout shifts.
- Keep CSS organized and maintainable.
- Avoid loading heavy libraries for simple interactions.
- Do not expose secrets in source files.
- Do not add forms that imply server-side submission unless a real service is configured.
- Do not claim that registration, contact forms, or payments work unless they have a valid destination and have been tested.

Prefer system fonts or optimized fonts with sensible fallbacks.

## 17. GitHub Pages configuration and deployment

Make deployment reproducible and documented.

Inspect and correctly configure:

- `url`
- `baseurl`
- Collection output settings.
- Permalink conventions.
- Asset paths.
- Jekyll dependencies.
- GitHub Pages build requirements.
- GitHub Actions permissions and deployment settings, if used.

Avoid hard-coded root-relative asset links that break when the site is hosted under a project path such as `/repository-name/`.

Use Jekyll's URL helpers and test the rendered output under the intended base path.

Choose the simplest reliable deployment approach:

1. GitHub Pages' built-in Jekyll build, if all dependencies are supported; or
2. A GitHub Actions workflow that builds the site and deploys the generated artifact when additional dependencies or validation steps require it.

Do not configure two competing deployment workflows.

Do not assume a workflow is operational merely because its YAML file exists. Check its syntax and repository requirements where possible, and document any steps that require configuration in GitHub repository settings.

Never commit credentials, tokens, or other secrets.

## 18. Content validation

Create a lightweight automated validation tool appropriate for the repository. Prefer Ruby if it integrates naturally with the Jekyll project and avoids unnecessary dependencies.

At minimum, validate:

- Required event fields.
- Unique event identifiers and slugs.
- Valid dates and time formats.
- Supported status and format values.
- Valid timezone identifiers where a suitable validation mechanism is available.
- Start and end time consistency.
- Required venue details for in-person events.
- Appropriate access details for online events.
- Poster file existence for local asset paths.
- Speaker references.
- Series references.
- Registration, recording, livestream, and map URL syntax where supplied.
- Invalid or contradictory lifecycle metadata.

Where practical, also check for duplicate event records and broken internal links.

Validation must distinguish between an error that blocks publication and a warning that requires editorial review.

Do not reject valid optional fields merely because they are absent.

Do not silently modify content during validation.

Document how to run the validator and ensure it can be used both locally and in the deployment workflow.

## 19. Implementation phases

Work incrementally. Complete each phase and check its output before moving on.

### Phase A — Foundation

- Inspect the repository.
- Confirm the existing architecture and deployment target.
- Establish or refine Jekyll configuration.
- Define the content schema and collection structure.
- Establish design tokens, typography, and layout conventions.
- Create the base layout, navigation, footer, and responsive stylesheet.

### Phase B — Content and page templates

- Implement the homepage.
- Implement the event archive and detail templates.
- Implement speakers, series, recurring schedules, and archive pages as appropriate.
- Add realistic demo content clearly marked as fictional.
- Implement poster rendering and venue details.
- Implement reusable event cards and metadata components.

### Phase C — Discovery and lifecycle

- Implement search and filtering.
- Implement upcoming and past event behavior.
- Implement postponed and cancelled states.
- Add timezone-aware event display.
- Add recurring class presentation.
- Ensure empty states and missing optional data are handled gracefully.

### Phase D — Quality and publishing

- Implement content validation.
- Add metadata, sitemap, RSS, and structured data.
- Verify accessibility and responsive behavior.
- Configure and test the GitHub Pages build.
- Document the publishing workflow.
- Run all feasible checks and fix identified problems.

Adjust the order where repository constraints make another sequence more appropriate, but preserve the core requirements.

## 20. Validation and acceptance criteria

The implementation is not complete until you have checked the following:

### Build and architecture

- The Jekyll build succeeds, or the exact blocker is documented.
- Collection configuration and permalink behavior are correct.
- No unnecessary frontend framework or server dependency was introduced.
- Templates are reusable and content is separate from presentation.
- The repository's existing work and uncommitted changes were preserved.

### Functionality

- The homepage renders event content.
- Event archive links lead to valid detail pages.
- Upcoming and past events behave consistently.
- Postponed and cancelled events display clear notices.
- Recurring classes are presented separately from one-off events.
- Search and filters work where implemented.
- Missing optional data does not produce broken or empty interface elements.
- Maps, registration, and external links are handled correctly when supplied.

### Design and accessibility

- The design is editorial and poster-led.
- Mobile, tablet, and desktop layouts are usable.
- Event information is available as readable HTML.
- Navigation and controls are keyboard accessible.
- Image fallbacks, focus indicators, and reduced-motion behavior work as intended.
- No obvious horizontal overflow or broken layout exists at common viewport widths.

### SEO and deployment

- Page titles and descriptions are generated correctly.
- Canonical URLs and `baseurl` work for the target deployment.
- Event structured data is generated from actual content.
- Sitemap and RSS work if configured.
- The deployment workflow is consistent with the selected GitHub Pages strategy.
- No secrets or fabricated production information are present.

### Publishing workflow

- A new event can be created by adding a content file and poster.
- An existing event can be updated without editing its template.
- The validator catches representative invalid data.
- The publishing documentation explains how to work with DeepSeek and OpenCode.

Run actual checks where the environment permits. Do not claim a visual test, accessibility audit, deployment, or validation passed unless you actually performed it.

## 21. Final report

When implementation is finished, provide a concise report containing:

1. What was implemented.
2. Important architectural decisions.
3. The content schema and how AI-assisted publishing works.
4. Files created or changed.
5. Commands run and their actual results.
6. Any unresolved failures, warnings, or assumptions.
7. How to run the website locally.
8. How to add or update an event using OpenCode.
9. How to publish changes through GitHub Pages.
10. Any remaining GitHub repository settings or manual actions required.

Include a short list of the most useful next improvements, but do not implement unrelated features merely to make the report look more comprehensive.

Do not commit, push, or deploy changes without explicit authorization.

## 22. Start now

Begin by inspecting the repository and its Git status.

Then present a concise plan, implement the website in the existing project, validate the work, and report the actual results.

Prioritize a coherent, visually excellent, maintainable first version over a large collection of incomplete features.

The final result should be a professional Islamic events publication whose visual identity is built around event posters and editorial presentation, and whose content can be maintained efficiently through AI-assisted Markdown/YAML editing.
