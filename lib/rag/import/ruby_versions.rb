require "open-uri"
require "yaml"

module Rag
  module Import
    module RubyVersions
      RELEASES_URL =
        "https://raw.githubusercontent.com/ruby/www.ruby-lang.org/master/_data/releases.yml".freeze

      Release = Struct.new(:version, :url, :sha256, keyword_init: true)

      def self.latest_stable
        stable = fetch_yaml.reject { |e| e["version"].to_s.include?("-") }
        latest = stable.max_by { |e| Gem::Version.new(e["version"]) }
        raise "No stable Ruby release found" unless latest

        Release.new(
          version: latest["version"].to_s,
          url: latest.dig("url", "gz"),
          sha256: latest.dig("sha256", "gz")
        )
      end

      def self.fetch_yaml
        YAML.safe_load(URI.open(RELEASES_URL).read, permitted_classes: [ Date ])
      end
    end
  end
end
