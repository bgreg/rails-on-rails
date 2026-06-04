require "tree_sitter"

module Rag
  module Import
    class CParser
      def self.parser
        parser = TreeSitter::Parser.new
        parser.language = CGrammar.language
        parser
      end

      def self.text(node, source)
        source.byteslice(node.start_byte...node.end_byte)
      end

      def self.named_children(node)
        return [] unless node

        (0...node.child_count).map { |i| node.child(i) }.select(&:named?)
      end

      def self.first_string_arg(call_node, source)
        str = named_children(call_node.child_by_field_name("arguments")).find { |a| a.type == :string_literal }
        str && text(str, source).delete_prefix('"').delete_suffix('"')
      end
    end
  end
end
