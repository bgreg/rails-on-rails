module Rag
  module Chat
    class PromptBuilder
      SYSTEM = <<~TXT.freeze
        You are a Rails expert. Answer ONLY from the provided sources. Every claim must cite the
        source it came from using the exact citation label in brackets. If the sources do not contain
        the answer, say so.
      TXT

      def initialize(question:, hits:)
        @question = question
        @hits = hits
      end

      def system_instructions = SYSTEM

      def context_block
        sources = @hits.map.with_index(1) do |hit, i|
          "Source #{i} [#{hit.chunk.citation}]:\n#{hit.chunk.body}"
        end.join("\n\n")

        <<~PROMPT
          Question: #{@question}

          Sources:
          #{sources}
        PROMPT
      end
    end
  end
end
