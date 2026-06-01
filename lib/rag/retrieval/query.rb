module Rag
  module Retrieval
    class Query
      attr_reader :text, :rails_version, :limit

      def initialize(text:, content_type: nil, rails_version: nil, limit: 8)
        @text = text
        @content_type = content_type
        @rails_version = rails_version
        @limit = limit
      end

      def content_types
        @content_type ? [ @content_type ] : %w[code text]
      end
    end
  end
end
