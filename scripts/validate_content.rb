#!/usr/bin/env ruby
# frozen_string_literal: true

require "date"
require "time"
require "uri"
require "yaml"
require "tzinfo"

ROOT = File.expand_path("..", __dir__)

module Validator
  STATUSES = %w[scheduled upcoming ongoing postponed cancelled completed].freeze
  DERIVED_STATUSES = %w[upcoming ongoing completed].freeze
  FORMATS = %w[in_person online hybrid].freeze
  DAYS = %w[Monday Tuesday Wednesday Thursday Friday Saturday Sunday].freeze
  LOCAL_POSTER = %r{\A/assets/}

  class Result
    attr_reader :errors, :warnings

    def initialize
      @errors = []
      @warnings = []
    end

    def error(file, message)
      @errors << "#{file}: #{message}"
    end

    def warning(file, message)
      @warnings << "#{file}: #{message}"
    end

    def ok?
      @errors.empty?
    end
  end

  module_function

  def run
    links_only = ARGV.include?("--links-only")
    baseurl = option("--baseurl") || ""

    result = Result.new
    if links_only
      check_links(result, baseurl)
    else
      validate_content(result)
      puts "Content validation"
      puts "  Events: #{files("_events").size} · Speakers: #{files("_speakers").size} · Series: #{files("_series").size} · Classes: #{files("_classes").size}"
    end

    result.warnings.each { |message| puts "  WARN  #{message}" }
    result.errors.each { |message| puts "  ERROR #{message}" }

    if links_only
      puts "  #{result.errors.empty? ? "Internal links OK" : "Internal links need attention"} (#{result.errors.size} errors)"
    else
      puts "  #{result.errors.empty? ? "No blocking errors" : "#{result.errors.size} blocking error(s)"} · #{result.warnings.size} warning(s)"
    end

    exit(result.ok? ? 0 : 1)
  end

  def option(name)
    index = ARGV.index(name)
    return nil unless index

    ARGV[index + 1]
  end

  def files(folder)
    Dir[File.join(ROOT, folder, "*.md")].sort
  end

  def relative(path)
    path.delete_prefix("#{ROOT}/")
  end

  def front_matter(path, result)
    raw = File.read(path)
    match = /\A---\s*\n(.*?)\n---\s*(?:\n|\z)/m.match(raw)
    unless match
      result.error(relative(path), "missing YAML front matter")
      return [nil, ""]
    end

    data = YAML.safe_load(match[1], permitted_classes: [Date, Time], aliases: true)
    unless data.is_a?(Hash)
      result.error(relative(path), "front matter must be a YAML mapping")
      return [nil, match.post_match]
    end

    [data, match.post_match.to_s]
  rescue Psych::SyntaxError => e
    result.error(relative(path), "invalid YAML: #{e.message}")
    [nil, ""]
  end

  def validate_content(result)
    categories = load_ids("_data/categories.yml")
    formats = load_ids("_data/formats.yml")

    speakers = validate_speakers(result)
    series = validate_series(result)
    validate_classes(result, speakers, series, categories, formats)
    validate_events(result, speakers, series, categories, formats)
  end

  def load_ids(path)
    data = YAML.safe_load(File.read(File.join(ROOT, path)), permitted_classes: [Date, Time])
    data.is_a?(Array) ? data.map { |item| item["id"] }.compact : []
  rescue StandardError
    []
  end

  def validate_speakers(result)
    refs = {}
    files("_speakers").each do |path|
      data, _body = front_matter(path, result)
      next unless data

      file = relative(path)
      ref = data["ref"].to_s
      basename = File.basename(path, ".md")
      result.error(file, "ref is required") if ref.empty?
      result.warning(file, "ref should match the filename (#{basename})") if !ref.empty? && ref != basename
      result.error(file, "duplicate speaker ref: #{ref}") if refs.key?(ref)
      refs[ref] = data unless ref.empty?
      result.error(file, "title is required") if data["title"].to_s.strip.empty?
      result.error(file, "role is required") if data["role"].to_s.strip.empty?
      result.error(file, "bio is required") if data["bio"].to_s.strip.empty?
      result.warning(file, "initials are useful for the portrait fallback") if data["initials"].to_s.strip.empty?
      result.warning(file, "website must be an http(s) URL") if data["website"] && !http_url?(data["website"])
      next unless data["portrait"]

      unless local_file?(data["portrait"])
        result.error(file, "portrait does not exist: #{data["portrait"]}")
      end
    end
    refs
  end

  def validate_series(result)
    refs = {}
    files("_series").each do |path|
      data, _body = front_matter(path, result)
      next unless data

      file = relative(path)
      ref = data["ref"].to_s
      basename = File.basename(path, ".md")
      result.error(file, "ref is required") if ref.empty?
      result.warning(file, "ref should match the filename (#{basename})") if !ref.empty? && ref != basename
      result.error(file, "duplicate series ref: #{ref}") if refs.key?(ref)
      refs[ref] = data unless ref.empty?
      result.error(file, "title is required") if data["title"].to_s.strip.empty?
      result.error(file, "description is required") if data["description"].to_s.strip.empty?
      result.warning(file, "artwork_alt is recommended when artwork is set") if data["artwork"] && data["artwork_alt"].to_s.strip.empty?
      if data["artwork"] && !local_file?(data["artwork"])
        result.error(file, "artwork does not exist: #{data["artwork"]}")
      end
    end
    refs
  end

  def validate_events(result, speakers, series, categories, formats)
    seen = {}
    files("_events").each do |path|
      data, body = front_matter(path, result)
      next unless data

      file = relative(path)
      basename = File.basename(path, ".md")
      result.warning(file, "filename should be a lowercase slug") unless basename.match?(/\A[a-z0-9]+(?:-[a-z0-9]+)*\z/)

      %w[title date start_time timezone status category format].each do |field|
        result.error(file, "#{field} is required") if data[field].to_s.strip.empty?
      end

      date = iso_date(data["date"])
      result.error(file, "date must use YYYY-MM-DD") unless date
      result.error(file, "start_time must use HH:MM (24-hour)") unless valid_time?(data["start_time"])
      result.error(file, "end_time must use HH:MM (24-hour)") if data["end_time"] && !valid_time?(data["end_time"])
      result.error(file, "timezone must be a valid IANA timezone") unless valid_timezone?(data["timezone"])

      status = data["status"].to_s
      result.error(file, "status must be one of: #{STATUSES.join(", ")}") unless STATUSES.include?(status)
      result.warning(file, "status '#{status}' is derived from the date at build time") if DERIVED_STATUSES.include?(status)

      format = data["format"].to_s
      result.error(file, "format must be one of: #{FORMATS.join(", ")}") unless FORMATS.include?(format)
      result.error(file, "category is not in _data/categories.yml") unless categories.include?(data["category"].to_s)
      result.warning(file, "format is not in _data/formats.yml") unless formats.include?(format)

      result.error(file, "a description is required (summary or body)") if data["summary"].to_s.strip.empty? && body.strip.empty?
      result.warning(file, "summary is recommended for cards and feeds") if data["summary"].to_s.strip.empty?

      if data["poster"].to_s.strip.empty?
        result.warning(file, "no poster set; the fallback will be used")
      else
        result.error(file, "poster does not exist: #{data["poster"]}") unless local_file?(data["poster"])
        result.warning(file, "poster_alt is required when a poster is set") if data["poster_alt"].to_s.strip.empty?
      end

      if data["share_image"] && !local_file?(data["share_image"])
        result.error(file, "share_image does not exist: #{data["share_image"]}")
      end

      if %w[in_person hybrid].include?(format)
        venue = data["venue"]
        if !venue.is_a?(Hash) || venue["name"].to_s.strip.empty? || venue["address"].to_s.strip.empty?
          result.error(file, "venue.name and venue.address are required for #{format} events")
        end
        if venue.is_a?(Hash) && venue["maps_url"] && !http_url?(venue["maps_url"])
          result.error(file, "venue.maps_url must be an http(s) URL")
        end
      end

      if format == "online" && [data["online_note"], data["registration_url"], data["livestream_url"]].all? { |value| value.to_s.strip.empty? }
        result.error(file, "online events need online_note, registration_url, or livestream_url")
      end

      %w[registration_url livestream_url recording_url].each do |field|
        value = data[field].to_s
        next if value.empty?
        next if valid_link?(value)

        result.error(file, "#{field} must be an http(s) or mailto URL")
      end

      Array(data["speakers"]).each do |speaker|
        result.error(file, "unknown speaker ref: #{speaker}") unless speakers.key?(speaker)
      end
      if data["series"].to_s != "" && !series.key?(data["series"])
        result.error(file, "unknown series ref: #{data["series"]}")
      end

      end_date = data["end_date"] ? iso_date(data["end_date"]) : nil
      if data["end_date"] && !end_date
        result.error(file, "end_date must use YYYY-MM-DD")
      elsif date && end_date && end_date < date
        result.error(file, "end_date is before date")
      end

      if date && data["end_date"].nil? && valid_time?(data["start_time"]) && valid_time?(data["end_time"])
        if minutes(data["end_time"]) <= minutes(data["start_time"])
          result.error(file, "end_time must be after start_time (or set end_date for an overnight event)")
        end
      end

      if %w[postponed cancelled].include?(status) && data["registration_url"].to_s != ""
        result.warning(file, "registration_url is set on a #{status} event; the active CTA will not be shown")
      end

      if data["recording_url"].to_s != "" && !%w[completed cancelled].include?(status) && date && date > Date.today
        result.warning(file, "recording_url is set on a future event")
      end

      key = [data["title"].to_s.downcase.strip, data["date"].to_s]
      result.warning(file, "possible duplicate event (same title and date)") if seen[key]
      seen[key] = true
    end
  end

  def validate_classes(result, speakers, series, _categories, formats)
    refs = {}
    files("_classes").each do |path|
      data, _body = front_matter(path, result)
      next unless data

      file = relative(path)
      ref = data["ref"].to_s
      basename = File.basename(path, ".md")
      result.error(file, "ref is required") if ref.empty?
      result.warning(file, "ref should match the filename (#{basename})") if !ref.empty? && ref != basename
      result.error(file, "duplicate class ref: #{ref}") if refs.key?(ref)
      refs[ref] = data unless ref.empty?

      %w[title teacher day start_time timezone format recurrence].each do |field|
        result.error(file, "#{field} is required") if data[field].to_s.strip.empty?
      end
      result.error(file, "teacher ref does not exist: #{data["teacher"]}") unless speakers.key?(data["teacher"])
      result.error(file, "day must be a weekday name") unless DAYS.include?(data["day"].to_s)
      result.error(file, "day_order must be 1–7") unless (1..7).cover?(data["day_order"].to_i)
      if DAYS.include?(data["day"].to_s) && data["day_order"].to_i != DAYS.index(data["day"]) + 1
        result.error(file, "day_order does not match day")
      end
      result.error(file, "start_time must use HH:MM") unless valid_time?(data["start_time"])
      result.error(file, "end_time must use HH:MM") if data["end_time"] && !valid_time?(data["end_time"])
      if valid_time?(data["start_time"]) && valid_time?(data["end_time"]) && minutes(data["end_time"]) <= minutes(data["start_time"])
        result.error(file, "end_time must be after start_time")
      end
      result.error(file, "timezone must be a valid IANA timezone") unless valid_timezone?(data["timezone"])
      result.error(file, "format must be one of: #{FORMATS.join(", ")}") unless FORMATS.include?(data["format"].to_s)
      result.warning(file, "format is not in _data/formats.yml") unless formats.include?(data["format"].to_s)

      if data["format"] != "online"
        venue = data["venue"]
        if !venue.is_a?(Hash) || venue["name"].to_s.strip.empty?
          result.error(file, "venue.name is required for in-person classes")
        end
      elsif data["online_note"].to_s.strip.empty?
        result.warning(file, "online_note is recommended for online classes")
      end

      if data["series"].to_s != "" && !series.key?(data["series"])
        result.error(file, "unknown series ref: #{data["series"]}")
      end

      %w[start_date end_date].each do |field|
        next if data[field].to_s.empty?
        result.error(file, "#{field} must use YYYY-MM-DD") unless iso_date(data[field])
      end
      if data["start_date"] && data["end_date"] && iso_date(data["start_date"]) && iso_date(data["end_date"])
        result.error(file, "end_date is before start_date") if iso_date(data["end_date"]) < iso_date(data["start_date"])
      end

      Array(data["exceptions"]).each do |exception|
        unless exception.is_a?(Hash) && iso_date(exception["date"])
          result.error(file, "each exception needs a valid date")
        end
      end
    end
  end

  def check_links(result, baseurl)
    site = File.join(ROOT, "_site")
    unless Dir.exist?(site)
      result.error("_site", "build the site before checking links")
      return
    end

    prefix = baseurl.to_s.sub(%r{/\z}, "")
    html_files = Dir[File.join(site, "**", "*.html")] + Dir[File.join(site, "*.xml")]
    checked = 0

    html_files.each do |path|
      content = File.read(path)
      content.scan(/(?:href|src)="([^"]+)"/).flatten.each do |target|
        next if target.start_with?("#", "mailto:", "tel:", "data:", "javascript:")
        next if target.match?(%r{\Ahttps?://})

        path_only = target.split("#").first.split("?").first
        next if path_only.empty? || path_only == "/"
        if !prefix.empty? && path_only.start_with?(prefix)
          path_only = path_only.delete_prefix(prefix)
        end

        checked += 1
        next if resolve_site_path?(site, path_only)

        result.error(relative(path), "broken internal link: #{target}")
      end
    end

    puts "Link check (#{checked} internal links)"
  end

  def resolve_site_path?(site, target)
    clean = target.sub(%r{\A/}, "")
    candidate = File.join(site, clean)
    return true if File.file?(candidate)
    return true if File.file?(File.join(candidate, "index.html"))
    return true if File.file?("#{candidate}.html")

    false
  end

  def valid_time?(value)
    value.to_s.match?(/\A([01]\d|2[0-3]):[0-5]\d\z/)
  end

  def minutes(value)
    hour, minute = value.to_s.split(":").map(&:to_i)
    (hour * 60) + minute
  end

  def valid_timezone?(value)
    TZInfo::Timezone.get(value.to_s)
    true
  rescue StandardError
    false
  end

  def iso_date(value)
    case value
    when Date then value
    when Time then Date.new(value.year, value.month, value.day)
    else Date.strptime(value.to_s, "%Y-%m-%d")
    end
  rescue ArgumentError, TypeError
    nil
  end

  def local_file?(value)
    return false unless value.to_s.match?(LOCAL_POSTER)

    File.file?(File.join(ROOT, value.sub(%r{\A/}, "")))
  end

  def http_url?(value)
    uri = URI.parse(value.to_s)
    %w[http https].include?(uri.scheme)
  rescue URI::InvalidURIError
    false
  end

  def valid_link?(value)
    uri = URI.parse(value.to_s)
    %w[http https mailto].include?(uri.scheme)
  rescue URI::InvalidURIError
    false
  end
end

Validator.run
