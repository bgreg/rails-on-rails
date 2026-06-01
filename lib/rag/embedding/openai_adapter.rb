module Rag
  module Embedding
    class OpenAIAdapter
      MODEL = "text-embedding-3-small"
      DIMENSIONS = 1536

      def embed(texts)
        RubyLLM.embed(Array(texts), model: MODEL).vectors
      rescue Rag::Embedding::Error
        raise
      rescue StandardError => e
        raise Rag::Embedding::Error, e.message
      end

      def model = MODEL
      def dimensions = DIMENSIONS
    end
  end
end
