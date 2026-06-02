module Rag
  module Import
    class GuideParser
      def initialize(markdown, guide_name:)
        @markdown = markdown
        @guide_name = guide_name
      end

      def sections
        result = []
        current = nil
        current_h2 = nil
        in_fence = false
        lines = @markdown.lines.map(&:chomp)
        i = 0
        while i < lines.length
          line = lines[i]
          if line.start_with?("```")
            in_fence = !in_fence
            current[:body] << line << "\n" if current
            i += 1
            next
          end
          nxt = lines[i + 1]
          unless in_fence
            if setext?(nxt, "=") && !line.strip.empty?
              i += 2
              next
            elsif setext?(nxt, "-") && !line.strip.empty?
              current_h2 = line.strip
              current = start_section(current_h2)
              result << current
              i += 2
              next
            elsif line.start_with?("### ")
              h3 = line.delete_prefix("### ").strip
              current = start_section([ current_h2, h3 ].compact.join(" > "))
              result << current
              i += 1
              next
            end
          end
          current[:body] << line << "\n" if current
          i += 1
        end
        result.each { |s| s[:body] = s[:body].strip }
        result.reject { |s| s[:body].empty? }
      end

      private

      def start_section(path)
        { heading_path: path, body: +"", guide_name: @guide_name }
      end

      def setext?(line, char)
        return false if line.nil?
        line.match?(/\A#{Regexp.escape(char)}{3,}\s*\z/)
      end
    end
  end
end
