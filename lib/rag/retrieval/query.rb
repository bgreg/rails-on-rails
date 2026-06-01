module Rag
  module Retrieval
    class Query
      attr_reader :text, :rails_version, :code_provider, :model_version, :limit

      def initialize(text:, content_type: nil, rails_version: nil, code_provider: nil, model_version: nil, limit: 8)
        @text = text
        @content_type = content_type
        @rails_version = rails_version
        @code_provider = code_provider || Rag::Config.code_embed_provider
        @model_version = model_version
        @limit = limit
      end

      def content_types
        @content_type ? [ @content_type ] : %w[code text]
      end
    end
  end
end
