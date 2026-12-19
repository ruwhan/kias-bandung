# frozen_string_literal: true

# Series pages and navigation links stay available in development, but are
# hidden from production builds unless `show_series_in_production: true` is set
# in _config.yml. Source files under _series/ and series.html remain intact.
module Majlis
  module SeriesVisibility
    module_function

    def apply(site)
      production = Jekyll.env == "production"
      show = !production || site.config["show_series_in_production"] == true
      site.config["show_series"] = show
      return if show

      site.pages.reject! { |page| page.name == "series.html" || page.url == "/series/" }

      collection = site.collections["series"]
      collection.docs.clear if collection

      navigation = site.data["navigation"]
      navigation.reject! { |item| item.is_a?(Hash) && item["key"] == "series" } if navigation.is_a?(Array)
    end
  end
end

Jekyll::Hooks.register :site, :post_read do |site|
  Majlis::SeriesVisibility.apply(site)
end
