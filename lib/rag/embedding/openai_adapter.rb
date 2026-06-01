module Rag
  module Embedding
    class OpenAIAdapter
      MODEL = "text-embedding-3-small"
      DIMENSIONS = 1536

      def embed(texts)
        RubyLLM.embed(Array(texts), model: MODEL).vectors
      end

      def model = MODEL
      def dimensions = DIMENSIONS
    end
  end
end
