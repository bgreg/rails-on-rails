module RagMcp
  class SearchService
    DEFAULT_LIMIT = 8
    MAX_LIMIT = 20
    VALID_CONTENT_TYPES = %w[code text].freeze

    def initialize(retriever: nil)
      @retriever = retriever
    end

    def call(query:, library_version: nil, ecosystem: nil, content_type: nil, limit: DEFAULT_LIMIT)
      retrieval_query = Rag::Retrieval::Query.new(
        text: query,
        library_version: presence(library_version),
        ecosystem: presence(ecosystem),
        content_type: content_type_filter(content_type),
        limit: clamp_limit(limit)
      )
      hits = retriever.retrieve(retrieval_query)
      { count: hits.size, results: hits.map { |hit| present(hit) } }
    end

    private

    def retriever
      @retriever ||= Rag::Retrieval::Retriever.new
    end

    def present(hit)
      chunk = hit.chunk
      {
        citation: chunk.citation,
        library_version: chunk.library_version,
        ecosystem: chunk.ecosystem,
        content_type: chunk.content_type,
        body: chunk.body
      }
    end

    def content_type_filter(value)
      filtered = presence(value)
      VALID_CONTENT_TYPES.include?(filtered) ? filtered : nil
    end

    def clamp_limit(limit)
      [ [ limit.to_i, 1 ].max, MAX_LIMIT ].min
    end

    def presence(value)
      return nil if value.nil?

      stripped = value.to_s.strip
      stripped.empty? ? nil : stripped
    end
  end
end
