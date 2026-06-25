require "open-uri"
require "yaml"

module Rag
  module Import
    module RubyVersions
      RELEASES_URL =
        "https://raw.githubusercontent.com/ruby/www.ruby-lang.org/master/_data/releases.yml".freeze

      Release = Struct.new(:version, :url, :sha256, keyword_init: true)

      def self.latest_stable
        latest = stable_entries.max_by { |e| Gem::Version.new(e["version"]) }
        raise "No stable Ruby release found" unless latest

        release_from(latest)
      end

      def self.find(version)
        entry = stable_entries.find { |e| e["version"].to_s == version.to_s }
        raise "Ruby #{version} not found among stable releases" unless entry

        release_from(entry)
      end

      def self.latest_in_major(major)
        prefix = "#{major}."
        latest = stable_entries
          .select { |e| e["version"].to_s.start_with?(prefix) }
          .max_by { |e| Gem::Version.new(e["version"]) }
        raise "No stable Ruby #{major}.x release found" unless latest

        release_from(latest)
      end

      def self.stable_entries
        fetch_yaml.reject { |e| e["version"].to_s.include?("-") }
      end

      def self.release_from(entry)
        Release.new(
          version: entry["version"].to_s,
          url: entry.dig("url", "gz"),
          sha256: entry.dig("sha256", "gz")
        )
      end

      def self.fetch_yaml
        YAML.safe_load(URI.open(RELEASES_URL).read, permitted_classes: [ Date ])
      end
    end
  end
end
