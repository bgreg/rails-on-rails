module Rag
  module Import
    module Annotator
      def self.call(chunk)
        meta = chunk[:symbol_metadata] || {}
        case chunk[:chunk_kind]
        when "method" then method_annotation(meta)
        when "class_body", "module_body" then namespace_annotation(chunk[:chunk_kind], meta)
        when "c_function" then c_function_annotation(meta)
        end
      end

      def self.c_function_annotation(meta)
        lines = [ "# c function: #{meta[:function_name]}", "# file: #{meta[:file]}" ]
        lines << "# implements: #{meta[:implements].join(', ')}" if filled?(meta[:implements])
        lines.join("\n")
      end

      def self.method_annotation(meta)
        kind = meta[:singleton] ? "singleton method" : "instance method"
        params = meta[:params].to_s.empty? ? "(none)" : meta[:params]
        [
          "# method: #{meta[:method_name]}",
          "# owner: #{meta[:nesting]}",
          "# kind: #{kind} (#{meta[:visibility]})",
          "# params: #{params}"
        ].join("\n")
      end

      def self.namespace_annotation(kind, meta)
        label = kind == "class_body" ? "class" : "module"
        header = "# #{label}: #{meta[:nesting]}"
        header += " < #{meta[:superclass]}" if meta[:superclass]
        lines = [ header ]
        lines << "# includes: #{meta[:includes].join(', ')}" if filled?(meta[:includes])
        lines << "# extends: #{meta[:extends].join(', ')}" if filled?(meta[:extends])
        lines << "# prepends: #{meta[:prepends].join(', ')}" if filled?(meta[:prepends])
        lines << "# macros: #{meta[:macros].join(', ')}" if filled?(meta[:macros])
        lines << "# metaprogramming: #{meta[:metaprogramming].join(', ')}" if filled?(meta[:metaprogramming])
        lines.join("\n")
      end

      def self.filled?(value)
        value.is_a?(Array) && value.any?
      end
    end
  end
end
