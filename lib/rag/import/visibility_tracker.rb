module Rag
  module Import
    class VisibilityTracker
      MODIFIERS = %w[public private protected].freeze

      def initialize
        @visibility = "public"
      end

      def observe(node)
        return unless node.is_a?(Prism::CallNode)
        return unless MODIFIERS.include?(node.name.to_s)
        return if node.arguments

        @visibility = node.name.to_s
      end

      attr_reader :visibility
    end
  end
end
