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

        seo = data["seo"].is_a?(Hash) ? data["seo"] : {}
        data["seo"] = seo.merge("type" => "WebPage") unless seo.key?("type")

        poster = data["poster"].to_s.strip
        share_image = data["share_image"].to_s.strip
        slug = File.basename(doc.path, ".*")
        derived_share_image = "/assets/share/#{slug}.jpg"
        has_derived_share_image = File.file?(File.join(site.source, derived_share_image.delete_prefix("/")))
        alt = data["poster_alt"].to_s.strip.empty? ? data["title"].to_s : data["poster_alt"].to_s

        if !share_image.empty?
          data["image"] = { "path" => share_image, "alt" => alt }
        elsif has_derived_share_image
          data["image"] = { "path" => derived_share_image, "width" => 1200, "height" => 630, "alt" => alt }
        elsif !poster.empty?
          data["image"] = { "path" => poster, "alt" => alt }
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
