require "open-uri"
require "json"

module Rag
  module Import
    module RailsVersions
      MAJORS = [ 6, 7, 8 ].freeze
      VERSIONS_URL = "https://rubygems.org/api/v1/versions/rails.json".freeze

      def self.latest_stable(majors: MAJORS)
        stable = fetch.reject { |v| v["prerelease"] }.filter_map { |v| safe_version(v["number"]) }
        majors.filter_map do |major|
          latest = stable.select { |gv| gv.segments.first == major }.max
          "v#{latest}" if latest
        end
      end

      def self.fetch
        JSON.parse(URI.open(VERSIONS_URL).read)
      end

      def self.safe_version(number)
        Gem::Version.new(number)
      rescue ArgumentError
        nil
      end
    end
  end
end
