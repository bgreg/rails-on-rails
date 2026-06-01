module Rag
  module Embedding
    class Router
      def initialize(code:, text:)
        @adapters = { "code" => code, "text" => text }
      end

      def embed(texts, content_type:, input_type: "document")
        adapter = @adapters.fetch(content_type.to_s) do
          raise ArgumentError, "unknown content_type: #{content_type}"
        end
        Result.new(vectors: adapter.embed(texts, input_type: input_type), model: adapter.model,
                   dimensions: adapter.dimensions, version: adapter.version)
      end

      def self.default
        new(
          code: OllamaAdapter.new(model: Rag::Config.code_embed_model, dimensions: Rag::Config.code_embed_dims,
                                  base: Rag::Config.code_embed_base),
          text: OllamaAdapter.new(model: Rag::Config.text_embed_model, dimensions: Rag::Config.text_embed_dims,
                                  base: Rag::Config.text_embed_base)
        )
      end
    end
  end
end
