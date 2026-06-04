module RagMcp
  module Formatter
    MAX_BODY = 1500

    module_function

    def render(query, result)
      return "No matches for #{query.inspect} in the knowledge corpus." if result[:count].to_i.zero?

      header = "#{result[:count]} match(es) for #{query.inspect} in the knowledge corpus " \
               "(each snippet cites its exact source):"
      blocks = result[:results].each_with_index.map do |row, index|
        version = [ row[:ecosystem], row[:library_version] ].compact.join(" ")
        "[#{index + 1}] #{row[:citation]}  (#{version}, #{row[:content_type]})\n" +
          body(row[:body])
      end
      ([ header ] + blocks).join("\n\n")
    end

    def body(text)
      text = text.to_s
      return text if text.length <= MAX_BODY

      "#{text[0, MAX_BODY]}\n... (truncated; open the cited file for the full source)"
    end
  end
end
