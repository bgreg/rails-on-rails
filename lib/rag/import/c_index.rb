module Rag
  module Import
    class CIndex
      DEFINE_CLASS = %w[rb_define_class rb_define_module].freeze

      def initialize
        @constants = {}
      end

      def scan(source)
        tree = CParser.parser.parse_string(nil, source)
        walk(tree.root_node, source)
        self
      end

      def constant_for(c_var)
        @constants[c_var] || c_var
      end

      private

      def walk(node, source)
        record(node, source) if node.type == :assignment_expression
        (0...node.child_count).each { |i| walk(node.child(i), source) }
      end

      def record(node, source)
        lhs = node.child_by_field_name("left")
        rhs = node.child_by_field_name("right")
        return unless lhs&.type == :identifier && rhs&.type == :call_expression

        fn = rhs.child_by_field_name("function")
        return unless fn && DEFINE_CLASS.include?(CParser.text(fn, source))

        name = CParser.first_string_arg(rhs, source)
        @constants[CParser.text(lhs, source)] = name if name
      end
    end
  end
end
