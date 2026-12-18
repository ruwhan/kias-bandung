# frozen_string_literal: true

require "date"
require "time"

# Lightweight i18n helpers backed by _data/i18n.yml.
# Usage in Liquid:
#   {{ "nav.events" | t }}
#   {{ event.date | ldate: "long" }}
module Majlis
  module I18n
    DEFAULT_LANG = "id"

    module_function

    def strings(site)
      site.data["i18n"] || {}
    end

    def lang(site)
      requested = (site.config["lang"] || site.config["default_lang"] || DEFAULT_LANG).to_s
      values = strings(site)[requested]
      values.is_a?(Hash) ? requested : (site.config["default_lang"] || DEFAULT_LANG).to_s
    end

    def lookup(site, key)
      parts = key.to_s.split(".")
      candidates = [lang(site), site.config["default_lang"], DEFAULT_LANG, "en"].compact.map(&:to_s).uniq
      candidates.each do |code|
        value = parts.reduce(strings(site)[code]) do |acc, part|
          acc.is_a?(Hash) ? acc[part] : nil
        end
        return value unless value.nil?
      end
      nil
    end

    def date_names(site)
      strings(site).dig(lang(site), "date_names") || {}
    end
  end

  module I18nFilters
    def t(key)
      site = @context.registers[:site]
      value = Majlis::I18n.lookup(site, key)
      value.nil? ? key.to_s : value
    end

    def ldate(input, style = "long")
      site = @context.registers[:site]
      date = coerce_date(input)
      return input.to_s unless date

      names = Majlis::I18n.date_names(site)
      days = names["days"] || %w[Sunday Monday Tuesday Wednesday Thursday Friday Saturday]
      days_short = names["days_short"] || %w[Sun Mon Tue Wed Thu Fri Sat]
      months = names["months"] || %w[January February March April May June July August September October November December]
      months_short = names["months_short"] || %w[Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec]

      day = date.day
      year = date.year
      weekday = date.wday
      month = date.month - 1

      case style.to_s
      when "long"
        "#{days[weekday]}, #{day} #{months[month]} #{year}"
      when "long_no_year"
        "#{days[weekday]}, #{day} #{months[month]}"
      when "date_long"
        "#{day} #{months[month]} #{year}"
      when "date_short"
        "#{day} #{months_short[month]} #{year}"
      when "date_short_no_year"
        "#{day} #{months_short[month]}"
      when "day_short"
        "#{days_short[weekday]}, #{day} #{months_short[month]} #{year}"
      when "day_short_no_year"
        "#{days_short[weekday]}, #{day} #{months_short[month]}"
      when "day_month"
        "#{days[weekday]}, #{day} #{months[month]}"
      when "month_day"
        "#{day} #{months[month]}"
      when "month_year"
        "#{months[month]} #{year}"
      when "month_short"
        months_short[month]
      when "day_full"
        days[weekday]
      else
        "#{days[weekday]}, #{day} #{months[month]} #{year}"
      end
    end

    private

    def coerce_date(input)
      return input.to_date if input.respond_to?(:to_date) && !input.is_a?(String)
      return Date.strptime(input.to_s, "%Y-%m-%d")
    rescue ArgumentError, TypeError
      begin
        Date.parse(input.to_s)
      rescue ArgumentError, TypeError
        nil
      end
    end
  end
end

Liquid::Template.register_filter(Majlis::I18nFilters)
