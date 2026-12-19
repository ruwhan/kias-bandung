# frozen_string_literal: true

# Fills in share-friendly SEO/social metadata for event pages so that every
# event gets its own title, summary, poster image, and absolute canonical URL
# when its link is shared. Existing explicit front matter values win.
module Majlis
  module SocialMeta
    module_function

    def apply(site)
      collection = site.collections["events"]
      return unless collection

      fallback_image = site.config["default_og_image"]

      collection.docs.each do |doc|
        data = doc.data

        summary = data["summary"].to_s.strip
        data["description"] = summary unless summary.empty?

        poster = data["poster"].to_s.strip
        if !poster.empty?
          data["image"] = {
            "path" => poster,
            "alt" => data["poster_alt"].to_s.strip.empty? ? data["title"].to_s : data["poster_alt"].to_s
          }
        elsif !fallback_image.to_s.strip.empty?
          data["image"] = {
            "path" => fallback_image,
            "width" => 1200,
            "height" => 630,
            "alt" => data["title"].to_s
          }
        end
      end
    end
  end
end

Jekyll::Hooks.register :site, :post_read do |site|
  Majlis::SocialMeta.apply(site)
end
