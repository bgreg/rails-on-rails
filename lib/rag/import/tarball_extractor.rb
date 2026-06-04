require "open-uri"
require "rubygems/package"
require "zlib"
require "digest"
require "tmpdir"
require "fileutils"
require "stringio"

module Rag
  module Import
    module TarballExtractor
      module_function

      def extract(url, sha256: nil, token: nil)
        dest = Dir.mktmpdir("rag-tarball-")
        data = URI.open(url, *auth(token)).read
        verify!(data, sha256) if sha256
        Gem::Package::TarReader.new(Zlib::GzipReader.new(StringIO.new(data))) do |tar|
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
        dest
      end

      def auth(token)
        token ? [ { "Authorization" => "Bearer #{token}" } ] : []
      end

      def verify!(data, expected)
        actual = Digest::SHA256.hexdigest(data)
        return if actual == expected

        raise "sha256 mismatch: expected #{expected}, got #{actual}"
      end

      def strip_root(name)
        name.split("/", 2).last.to_s
      end
    end
  end
end
