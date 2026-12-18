# frozen_string_literal: true

require "date"
require "time"
require "tzinfo"

# Adds timezone-aware lifecycle data to every event at build time so that
# Liquid templates can sort and filter without reinterpreting local times.
module Majlis
  module EventLifecycle
    module_function

    def apply(site)
      collection = site.collections["events"]
      return unless collection

      now = site.time.utc

      collection.docs.each do |doc|
        data = doc.data
        status = data["status"].to_s.strip
        status = "scheduled" if status.empty?

        begin
          timezone = TZInfo::Timezone.get(data["timezone"].to_s)
          date = parse_date(data["date"])
          start_hour, start_minute = parse_time(data["start_time"], "start_time")
          start_local = timezone.local_time(
            date.year, date.month, date.day, start_hour, start_minute, 0
          )

          end_date = data["end_date"] ? parse_date(data["end_date"]) : date
          end_value = data["end_time"].to_s.strip
          has_end = !data["end_date"].nil? || !end_value.empty?

          if end_value.empty?
            end_hour = 23
            end_minute = 59
          else
            end_hour, end_minute = parse_time(end_value, "end_time")
          end
          end_local = timezone.local_time(
            end_date.year, end_date.month, end_date.day, end_hour, end_minute, 0
          )

          start_utc = start_local.getutc
          end_utc = end_local.getutc
          end_utc = start_utc unless has_end
          end_local = start_local unless has_end

          if end_utc < start_utc
            raise ArgumentError, "end time is before the start time"
          end

          lifecycle =
            case status
            when "cancelled" then "cancelled"
            when "postponed" then "postponed"
            else
              if now >= end_utc
                "completed"
              elsif now >= start_utc
                "ongoing"
              else
                "upcoming"
              end
            end

          data["status"] = status
          data["lifecycle"] = lifecycle
          data["is_active"] = %w[upcoming ongoing].include?(lifecycle)
          data["is_upcoming_list"] = %w[upcoming ongoing postponed].include?(lifecycle)
          data["is_past"] = lifecycle == "completed"
          data["is_archive"] = %w[completed cancelled].include?(lifecycle)
          data["sort_key"] = start_utc
          data["start_timestamp"] = start_utc.to_i
          data["end_timestamp"] = end_utc.to_i
          data["starts_at_iso"] = start_local.iso8601
          data["ends_at_iso"] = end_local.iso8601 if has_end
          data["has_end"] = has_end
          data["utc_offset_label"] = start_local.strftime("%:z")
          data["timezone_abbr"] = timezone.period_for_utc(start_utc).abbreviation.to_s
        rescue StandardError => e
          data["lifecycle"] = "invalid"
          data["is_active"] = false
          data["is_upcoming_list"] = false
          data["is_past"] = false
          data["is_archive"] = false
          data["sort_key"] = Time.at(0).utc
          data["has_end"] = false
          Jekyll.logger.warn "Event lifecycle:", "#{doc.relative_path}: #{e.message}"
        end
      end
    end

    def parse_date(value)
      case value
      when DateTime then value.to_date
      when Time then Date.new(value.year, value.month, value.day)
      when Date then value
      else Date.strptime(value.to_s, "%Y-%m-%d")
      end
    end

    def parse_time(value, field)
      match = /\A([01]\d|2[0-3]):([0-5]\d)\z/.match(value.to_s)
      raise ArgumentError, "#{field} must use 24-hour HH:MM" unless match

      [match[1].to_i, match[2].to_i]
    end
  end
end

Jekyll::Hooks.register :site, :post_read do |site|
  Majlis::EventLifecycle.apply(site)
end
