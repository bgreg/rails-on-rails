require "open-uri"
require "json"

module Rag
  module Import
    module RubyRefBranches
      REPO = "rubyreferences/rubyref".freeze
      API = "https://api.github.com/repos/#{REPO}/branches?per_page=100".freeze
      PATTERN = /\Aruby\d+\.\d+\z/

      def self.versioned
        fetch_names.select { |n| n.match?(PATTERN) }.sort
      end

      def self.fetch_names
        JSON.parse(URI.open(API).read).map { |b| b["name"] }
      end
    end
  end
end
