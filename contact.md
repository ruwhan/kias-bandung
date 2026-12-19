---
layout: page
title: Kontak & kunjungan
subtitle: Pertanyaan, petunjuk arah, dan undangan hangat.
eyebrow: Hubungi kami
permalink: /contact/
description: >-
  Hubungi Majlis untuk pertanyaan, penawaran pemateri, kebutuhan akses, atau
  rencana kunjungan pertama.
---

Tidak ada formulir kontak di sini. Orang sungguhan membaca kotak masuk, dan email adalah cara termudah untuk menghubungi kami.

## Kirim pesan

- **Pertanyaan umum:** [{{ site.data.organization.email }}](mailto:{{ site.data.organization.email }})
- **Penawaran pemateri:** sertakan topik, tanggal, dan audiens yang diusulkan dalam pesan Anda.
- **Kebutuhan akses:** beri tahu kami apa yang akan memudahkan Anda menghadiri pertemuan, dan kami akan berusaha sebaik mungkin.

## Kunjungi kami

{% assign venue = site.data.organization.venue %}
**{{ venue.name }}**<br>
{{ venue.address }}

{% if venue.maps_url %}[Dapatkan petunjuk arah]({{ venue.maps_url }}){% endif %}
{% if site.data.organization.website %}[{{ site.data.organization.website | remove: 'https://' | remove: 'http://' }}]({{ site.data.organization.website }}){% endif %}

Pintu biasanya dibuka 30 menit sebelum sesi. Jika Anda datang pertama kali, tiba sedikit lebih awal dan seseorang akan membantu Anda menemukan tempat duduk. Ruang salat dan akses tanpa tangga tersedia.

## Yang dapat diharapkan

- Berpakaian nyaman dan sopan.
- Keluarga dipersilakan; anak tetap bersama pendamping.
- Hidangan ringan disajikan setelah sebagian besar pertemuan.
- Tidak ada biaya dan tidak perlu keanggotaan.

{% if site.data.organization.social.instagram or site.data.organization.social.youtube or site.data.organization.social.telegram %}
## Ikuti kami

{% if site.data.organization.social.instagram %}- [Instagram]({{ site.data.organization.social.instagram }}){% endif %}
{% if site.data.organization.social.youtube %}- [YouTube]({{ site.data.organization.social.youtube }}){% endif %}
{% if site.data.organization.social.telegram %}- [Telegram]({{ site.data.organization.social.telegram }}){% endif %}
{% endif %}

<p class="demo-note">Alamat email, tempat, dan lokasi di halaman ini adalah placeholder demo. Ganti di <code>_data/organization.yml</code> sebelum publikasi.</p>
