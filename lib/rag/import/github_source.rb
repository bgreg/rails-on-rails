require "open-uri"
require "rubygems/package"
require "zlib"
require "digest"
require "tmpdir"
require "fileutils"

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
      def library_version = Rag::Import::Version.normalize(@ref)
      def ecosystem = "gems"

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
        dest = Dir.mktmpdir("rails-#{@ref}-")
        URI.open(url) do |io|
          Gem::Package::TarReader.new(Zlib::GzipReader.new(io)) do |tar|
            tar.each do |entry|
              path = File.join(dest, strip_root(entry.full_name))
              if entry.directory?
                FileUtils.mkdir_p(path)
              elsif entry.file?
                FileUtils.mkdir_p(File.dirname(path))
                File.binwrite(path, entry.read)
              end
            end
          end
        end
        dest
      end

      def strip_root(name)
        name.split("/", 2).last.to_s
      end
    end
  end
end
