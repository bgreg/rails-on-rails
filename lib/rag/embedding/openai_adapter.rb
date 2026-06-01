module Rag
  module Embedding
    class OpenAIAdapter
      MODEL = "text-embedding-3-small"
      DIMENSIONS = 1536

      def embed(texts)
        result = RubyLLM.embed(Array(texts), model: MODEL)
        normalize(result.vectors, texts)
      end

      def model = MODEL
      def dimensions = DIMENSIONS

      private

      def normalize(vectors, texts)
        texts.is_a?(Array) ? vectors : [vectors]
      end
    end
  end
end
