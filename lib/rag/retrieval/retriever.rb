module Rag
  module Retrieval
    class Retriever
      def initialize(embedder: nil)
        @embedder = embedder
      end

      def retrieve(query)
        embedder = @embedder || Rag::Embedding::Router.build(code_provider: query.code_provider)
        rankings = vector_rankings(query, embedder) + [ keyword_ranking(query) ]
        chunk_ids = RRF.fuse(rankings, k: 60).first(query.limit)
        chunks = Rag::Chunk.where(id: chunk_ids).index_by(&:id)
        chunk_ids.filter_map { |id| chunks[id] }.map { |c| Hit.new(chunk: c, score: nil) }
      end

      private

      def vector_rankings(query, embedder)
        query.content_types.map do |content_type|
          vector = embedder.embed([ query.text ], content_type: content_type, input_type: "query").vectors.first
          store = Rag::Embedding::Stores.for(content_type: content_type, provider: query.code_provider)
          scope = store.joins(:chunk)
          scope = scope.where(rag_chunks: { library_version: query.library_version }) if query.library_version
          scope = scope.where(rag_chunks: { ecosystem: query.ecosystem }) if query.ecosystem
          scope = scope.where(embed_model_version: query.model_version) if query.model_version
          scope.nearest_neighbors(:embedding, vector, distance: "cosine").limit(query.limit).to_a.map(&:chunk_id)
        end
      end

      def keyword_ranking(query)
        scope = Rag::Chunk.where(content_type: query.content_types)
        scope = scope.where(library_version: query.library_version) if query.library_version
        scope = scope.where(ecosystem: query.ecosystem) if query.ecosystem
        ranked = scope.where("tsv @@ plainto_tsquery('english', ?)", query.text)
        tsq = Rag::Chunk.connection.quote(query.text)
        ranked
          .order(Arel.sql("ts_rank(tsv, plainto_tsquery('english', #{tsq})) DESC"))
          .limit(query.limit)
          .map(&:id)
      end
    end
  end
end
