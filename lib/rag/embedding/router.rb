module Rag
  module Embedding
    class Router
      def initialize(code:, text:)
        @adapters = { "code" => code, "text" => text }
      end

      def embed(texts, content_type:)
        adapter = @adapters.fetch(content_type.to_s) do
          raise ArgumentError, "unknown content_type: #{content_type}"
        end
        Result.new(vectors: adapter.embed(texts), model: adapter.model, dimensions: adapter.dimensions)
      end

      def self.default
        new(code: VoyageAdapter.new, text: OpenAIAdapter.new)
      end
    end
  end
end
