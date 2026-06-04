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
        str && unwrap_string(str, source)
      end

      def self.unwrap_string(node, source)
        text(node, source).delete_prefix('"').delete_suffix('"')
      end

      BINDINGS = {
        "rb_define_method" => "instance",
        "rb_define_private_method" => "instance (private)",
        "rb_define_protected_method" => "instance (protected)",
        "rb_define_singleton_method" => "singleton",
        "rb_define_module_function" => "module_function",
        "rb_define_global_function" => "global"
      }.freeze

      def initialize(source, file:, index:)
        @source = source
        @file = file
        @index = index
      end

      def chunks
        root = self.class.parser.parse_string(nil, @source).root_node
        @bindings = collect_bindings(root)
        result = []
        pending_comment = nil
        self.class.named_children(root).each do |node|
          case node.type
          when :comment then pending_comment = node
          when :function_definition
            result << chunk_for(node, pending_comment)
            pending_comment = nil
          else pending_comment = nil
          end
        end
        result
      end

      private

      def chunk_for(fn, comment)
        name = function_name(fn)
        binds = @bindings[name] || []
        prose = call_seq(comment)
        {
          chunk_kind: "c_function",
          body: text(fn),
          start_line: line_at(fn.start_byte),
          end_line: line_at(fn.end_byte),
          symbol_metadata: {
            function_name: name, file: @file, static: static?(fn),
            implements: binds.map { |b| "#{b[:receiver]}##{b[:method]} (#{b[:kind]})" }
          },
          prose_annotation: prose,
          prose_source: prose ? "rdoc" : nil
        }
      end

      def collect_bindings(root)
        map = Hash.new { |h, k| h[k] = [] }
        each_call(root) do |call|
          fn = call.child_by_field_name("function")
          kind = fn && BINDINGS[text(fn)]
          next unless kind

          args = self.class.named_children(call.child_by_field_name("arguments"))
          next if args.size < 3

          receiver = @index.constant_for(text(args[0]))
          method = string_value(args[1])
          c_func = args[2].type == :identifier ? text(args[2]) : nil
          map[c_func] << { receiver: receiver, method: method, kind: kind } if c_func && method
        end
        map
      end

      def each_call(node, &block)
        block.call(node) if node.type == :call_expression
        (0...node.child_count).each { |i| each_call(node.child(i), &block) }
      end

      def function_name(fn)
        decl = fn.child_by_field_name("declarator")
        decl = decl.child_by_field_name("declarator") while decl && decl.type != :function_declarator
        id = decl&.child_by_field_name("declarator")
        id && text(id)
      end

      def static?(fn)
        self.class.named_children(fn).any? { |c| c.type == :storage_class_specifier && text(c) == "static" }
      end

      def call_seq(comment)
        return nil unless comment

        body = text(comment)
        body.include?("call-seq") || body.length > 40 ? body : nil
      end

      def string_value(node)
        self.class.unwrap_string(node, @source) if node&.type == :string_literal
      end

      def line_at(byte)
        @source.byteslice(0, byte).to_s.count("\n") + 1
      end

      def text(node) = self.class.text(node, @source)
    end
  end
end
