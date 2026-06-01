require "prism"

module Rag
  module Import
    class RubyParser
      def initialize(source)
        @source = source
      end

      def chunks
        @chunks = []
        result = Prism.parse(@source)
        walk(result.value.statements&.body || [], nesting: [])
        @chunks
      end

      private

      def walk(nodes, nesting:)
        nodes.each do |node|
          case node
          when Prism::ModuleNode then handle_namespace(node, nesting, "module_body")
          when Prism::ClassNode  then handle_namespace(node, nesting, "class_body")
          when Prism::DefNode    then add_method(node, nesting, "public")
          end
        end
      end

      def handle_namespace(node, nesting, kind)
        name = node.constant_path.slice
        new_nesting = nesting + [ name ]
        body_nodes = node.body&.body || []

        @chunks << {
          chunk_kind: kind,
          body: namespace_body_source(node, body_nodes),
          start_line: node.location.start_line,
          end_line: node.location.end_line,
          symbol_metadata: { nesting: new_nesting.join("::"), name: name }.merge(namespace_facts(node, body_nodes))
        }

        tracker = VisibilityTracker.new
        body_nodes.each do |child|
          tracker.observe(child)
          case child
          when Prism::ModuleNode then handle_namespace(child, new_nesting, "module_body")
          when Prism::ClassNode  then handle_namespace(child, new_nesting, "class_body")
          when Prism::DefNode    then add_method(child, new_nesting, tracker.visibility)
          end
        end
      end

      def add_method(node, nesting, visibility)
        @chunks << {
          chunk_kind: "method",
          body: node.location.slice,
          start_line: node.location.start_line,
          end_line: node.location.end_line,
          symbol_metadata: {
            method_name: node.name.to_s,
            nesting: nesting.join("::"),
            singleton: !node.receiver.nil?,
            visibility: visibility,
            params: node.parameters&.slice.to_s
          }
        }
      end

      def namespace_facts(node, body_nodes)
        facts = { superclass: (node.is_a?(Prism::ClassNode) ? node.superclass&.slice : nil),
                  includes: [], extends: [], prepends: [], macros: [], metaprogramming: [] }
        body_nodes.each { |child| observe_fact(facts, child) }
        facts[:macros].uniq!
        facts[:metaprogramming].uniq!
        facts
      end

      def observe_fact(facts, child)
        if child.is_a?(Prism::CallNode)
          args = child.arguments&.arguments&.map(&:slice) || []
          case child.name.to_s
          when "include" then facts[:includes].concat(args)
          when "extend" then facts[:extends].concat(args)
          when "prepend" then facts[:prepends].concat(args)
          when "delegate", "attr_reader", "attr_writer", "attr_accessor" then facts[:macros] << child.name.to_s
          when "define_method" then facts[:metaprogramming] << "define_method"
          end
        elsif child.is_a?(Prism::DefNode) && %w[method_missing respond_to_missing?].include?(child.name.to_s)
          facts[:metaprogramming] << child.name.to_s
        end
      end

      def namespace_body_source(node, body_nodes)
        non_definitions = body_nodes.reject do |n|
          n.is_a?(Prism::DefNode) || n.is_a?(Prism::ClassNode) || n.is_a?(Prism::ModuleNode)
        end
        header = node.location.slice.lines.first.to_s.strip
        decls = non_definitions.map { |n| n.location.slice }.join("\n")
        [ header, decls ].reject(&:empty?).join("\n")
      end
    end
  end
end
