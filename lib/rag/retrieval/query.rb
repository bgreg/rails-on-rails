module Rag
  module Retrieval
    class Query
      attr_reader :text, :rails_version, :source_type, :limit

      def initialize(text:, content_type: nil, rails_version: nil, source_type: nil, limit: 8)
        @text = text
        @content_type = content_type
        @rails_version = rails_version
        @source_type = source_type
        @limit = limit
      end

      def content_types
        @content_type ? [ @content_type ] : %w[code text]
      end
    end
  end
end
