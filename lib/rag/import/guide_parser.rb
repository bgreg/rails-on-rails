module Rag
  module Import
    class GuideParser
      def initialize(markdown, guide_name:)
        @markdown = markdown
        @guide_name = guide_name
      end

      ATX = /\A(\#{1,6})\s+(.+?)\s*\#*\z/

      def sections
        result = []
        current = nil
        current_h2 = nil
        in_fence = false
        lines = strip_front_matter(@markdown).lines.map(&:chomp)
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
            if (m = line.match(ATX))
              current, current_h2 = atx_section(m[1].length, m[2].strip, current_h2)
              result << current
              i += 1
              next
            elsif setext?(nxt, "=") && !line.strip.empty?
              i += 2
              next
            elsif setext?(nxt, "-") && !line.strip.empty?
              current_h2 = line.strip
              current = start_section(current_h2)
              result << current
              i += 2
              next
            end
          end
          current[:body] << strip_inline(line) << "\n" if current
          i += 1
        end
        result.each { |s| s[:body] = s[:body].strip }
        result.reject { |s| s[:body].empty? }
      end

      private

      def atx_section(level, title, current_h2)
        case level
        when 1 then [ start_section(title), nil ]
        when 2 then [ start_section(title), title ]
        else [ start_section([ current_h2, title ].compact.join(" > ")), current_h2 ]
        end
      end

      def strip_front_matter(md)
        return md unless md.start_with?("---\n", "---\r\n")

        lines = md.lines
        closing = lines[1..].index { |l| l.strip == "---" }
        closing ? lines[(closing + 2)..].join : md
      end

      def strip_inline(line)
        line.gsub(/\{%.*?%\}/, "").gsub(/\{\{.*?\}\}/, "")
      end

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
