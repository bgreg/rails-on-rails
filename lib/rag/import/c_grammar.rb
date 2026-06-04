require "tree_sitter"
require "tmpdir"
require "fileutils"

module Rag
  module Import
    module CGrammar
      class MissingError < StandardError; end

      REPO = "https://github.com/tree-sitter/tree-sitter-c.git".freeze
      REF = "v0.23.4".freeze
      LIB_DIR = Rails.root.join("vendor/tree-sitter-parsers")

      def self.ext = RUBY_PLATFORM.include?("darwin") ? "dylib" : "so"
      def self.path = LIB_DIR.join("libtree-sitter-c.#{ext}")

      def self.language
        @language ||= begin
          unless path.exist?
            raise MissingError, "tree-sitter-c grammar missing at #{path}. Run `bin/rails rag:grammars:build`."
          end

          TreeSitter::Language.load("c", path.to_s)
        end
      end

      def self.build!
        FileUtils.mkdir_p(LIB_DIR)
        Dir.mktmpdir("tree-sitter-c-") do |dir|
          system("git", "clone", "--depth", "1", "--branch", REF, REPO, dir, exception: true)
          src = File.join(dir, "src")
          system("cc", "-fPIC", "-shared", "-I", src, File.join(src, "parser.c"), "-o", path.to_s, exception: true)
        end
        path
      end
    end
  end
end
