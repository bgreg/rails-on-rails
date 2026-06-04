require "digest"
require "pathname"

module Rag
  module Import
    class GithubSource
      LOCATOR = "https://github.com/rails/rails".freeze

      def initialize(version_tag, token: ENV["GITHUB_TOKEN"])
        @ref = version_tag
        @token = token
      end

      attr_reader :ref

      def locator = LOCATOR
      def source_type = "github_repo"
      def library_version = Rag::Import::Version.normalize(@ref)
      def library_version_for(_path) = library_version
      def ecosystem = "gems"

      def ingestion_groups
        [ { files: ruby_files, doc_type: "ruby_source" },
          { files: guide_files, doc_type: "markdown_guide" } ]
      end

      def extract_dir
        @extract_dir ||= download_and_extract
      end

      def ruby_files
        Dir[File.join(extract_dir, "**", "*.rb")].reject do |path|
          rel = "/#{relative_path(path)}"
          rel.include?("/test/") ||
            rel.include?("/spec/") ||
            rel.include?("/dummy/") ||
            rel.include?("/fixtures/") ||
            rel.include?("/generators/templates/")
        end
      end

      def guide_files
        Dir[File.join(extract_dir, "guides", "source", "*.md")]
      end

      def content_hash
        @content_hash ||= Digest::SHA256.hexdigest(@ref)
      end

      def relative_path(absolute)
        Pathname(absolute).relative_path_from(Pathname(extract_dir)).to_s
      end

      private

      def download_and_extract
        url = "https://codeload.github.com/rails/rails/tar.gz/refs/tags/#{@ref}"
        TarballExtractor.extract(url, token: @token)
      end
    end
  end
end
