require "digest"
require "pathname"

module Rag
  module Import
    class GithubDocsSource
      VERSION_FILENAME = /\A\d+\.\d+\z/

      def initialize(repo:, ref:, source_type:, locator:, doc_type:, content_globs:,
                     version: nil, version_by_filename: false)
        @repo = repo
        @ref = ref
        @source_type = source_type
        @locator = locator
        @doc_type = doc_type
        @content_globs = content_globs
        @version = version
        @version_by_filename = version_by_filename
      end

      attr_reader :ref, :locator, :source_type

      def ecosystem = "ruby-lang"
      def library_version = @version
      def content_hash = Digest::SHA256.hexdigest("#{@repo}@#{@ref}")

      def library_version_for(path)
        return @version unless @version_by_filename

        base = File.basename(path, ".*")
        base.match?(VERSION_FILENAME) ? Rag::Import::Version.normalize(base) : nil
      end

      def extract_dir
        @extract_dir ||= TarballExtractor.extract(
          "https://codeload.github.com/#{@repo}/tar.gz/refs/heads/#{@ref}"
        )
      end

      def relative_path(absolute)
        Pathname(absolute).relative_path_from(Pathname(extract_dir)).to_s
      end

      def md_files
        @content_globs
          .flat_map { |glob| Dir[File.join(extract_dir, glob)] }
          .uniq
          .reject { |abs| relative_path(abs).split("/").any? { |seg| seg.start_with?("_") } }
          .sort
      end

      def ingestion_groups
        [ { files: md_files, doc_type: @doc_type } ]
      end
    end
  end
end
