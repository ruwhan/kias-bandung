---
layout: page
title: Contact & visits
subtitle: Questions, directions, and a warm invitation.
eyebrow: Get in touch
permalink: /contact/
description: >-
  Contact Majlis with questions, speaker enquiries, access needs, or to plan a
  first visit.
---

There is no contact form here. A real person reads the inbox, and email is the simplest way to reach us.

## Write to us

- **General questions:** [{{ site.data.organization.email }}](mailto:{{ site.data.organization.email }})
- **Speaker enquiries:** please include the proposed topic, date, and audience in your message.
- **Access needs:** tell us what would make a gathering easier to attend, and we will do our best.

## Visit us

{% assign venue = site.data.organization.venue %}
**{{ venue.name }}**<br>
{{ venue.address }}

{% if venue.maps_url %}[Get directions]({{ venue.maps_url }}){% endif %}

Doors usually open 30 minutes before a session. If you are coming for the first time, arrive a little early and someone will help you find a seat. Prayer space and step-free access are available.

## What to expect

- Dress comfortably and modestly.
- Families are welcome; children remain with a guardian.
- Light refreshments are served after most gatherings.
- No fee and no membership are required.

{% if site.data.organization.social.instagram or site.data.organization.social.youtube or site.data.organization.social.telegram %}
## Follow along

{% if site.data.organization.social.instagram %}- [Instagram]({{ site.data.organization.social.instagram }}){% endif %}
{% if site.data.organization.social.youtube %}- [YouTube]({{ site.data.organization.social.youtube }}){% endif %}
{% if site.data.organization.social.telegram %}- [Telegram]({{ site.data.organization.social.telegram }}){% endif %}
{% endif %}

<p class="demo-note">The email address, venue, and location on this page are demo placeholders. Replace them in <code>_data/organization.yml</code> before publishing.</p>
