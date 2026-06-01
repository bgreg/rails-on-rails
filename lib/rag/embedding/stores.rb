module Rag
  module Embedding
    module Stores
      def self.for(content_type:, provider: nil)
        return Rag::DocEmbedding unless content_type == "code"

        (provider || Rag::Config.code_embed_provider).to_s == "voyage" ? Rag::VoyageCodeEmbedding : Rag::CodeEmbedding
      end
    end
  end
end
