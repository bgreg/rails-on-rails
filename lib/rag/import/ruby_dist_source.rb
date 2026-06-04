require "digest"
require "pathname"

module Rag
  module Import
    class RubyDistSource
      LOCATOR = "https://www.ruby-lang.org".freeze
      EXCLUDE_DIRS = %w[
        /test/ /spec/ /bootstraptest/ /benchmark/ /sample/ /tool/ /win32/ /wasm/
        /coroutine/ /ccan/ /missing/ /.github/
      ].freeze
      EXCLUDE_C_FILES = %w[parse.c lex.c id.c probes.h revision.h verconf.h].freeze

      def initialize(release)
        @release = release
      end

      def ref = @release.version
      def locator = LOCATOR
      def source_type = "ruby_release"
      def ecosystem = "ruby-lang"
      def library_version = Rag::Import::Version.normalize(@release.version)
      def library_version_for(_path) = library_version
      def content_hash = Digest::SHA256.hexdigest("#{@release.sha256}#{@release.version}")

      def extract_dir
        @extract_dir ||= TarballExtractor.extract(@release.url, sha256: @release.sha256)
      end

      def relative_path(absolute)
        Pathname(absolute).relative_path_from(Pathname(extract_dir)).to_s
      end

      def c_files
        glob("**/*.c").reject do |path|
          rel = relative_path(path)
          excluded_dir?(path) || EXCLUDE_C_FILES.include?(File.basename(rel)) || rel.include?("prelude")
        end
      end

      def ruby_files
        glob("**/*.rb").reject { |path| excluded_dir?(path) }
      end

      def doc_files
        glob("doc/**/*.rdoc") + glob("doc/**/*.md")
      end

      def ingestion_groups
        [ { files: c_files, doc_type: "c_source" },
          { files: ruby_files, doc_type: "ruby_source" },
          { files: doc_files, doc_type: "ruby_doc" } ]
      end

      private

      def glob(pattern) = Dir[File.join(extract_dir, pattern)]

      def excluded_dir?(path)
        rel = "/#{relative_path(path)}"
        EXCLUDE_DIRS.any? { |dir| rel.include?(dir) }
      end
    end
  end
end
