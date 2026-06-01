module Rag
  module Retrieval
    Hit = Struct.new(:chunk, :score, keyword_init: true)

    class Retriever
      def initialize(embedder: Rag::Embedding::Router.default)
        @embedder = embedder
      end

      def retrieve(query)
        rankings = vector_rankings(query) + [keyword_ranking(query)]
        chunk_ids = RRF.fuse(rankings, k: 60).first(query.limit)
        chunks = Rag::Chunk.where(id: chunk_ids).index_by(&:id)
        chunk_ids.filter_map { |id| chunks[id] }.map { |c| Hit.new(chunk: c, score: nil) }
      end

      private

      def vector_rankings(query)
        query.content_types.map do |content_type|
          vector = @embedder.embed([query.text], content_type: content_type).vectors.first
          model = content_type == "code" ? Rag::CodeEmbedding : Rag::DocEmbedding
          scope = model.joins(:chunk)
          scope = scope.where(rag_chunks: { rails_version: query.rails_version }) if query.rails_version
          scope.nearest_neighbors(:embedding, vector, distance: "cosine").limit(query.limit).to_a.map(&:chunk_id)
        end
      end

      def keyword_ranking(query)
        scope = Rag::Chunk.where(content_type: query.content_types)
        scope = scope.where(rails_version: query.rails_version) if query.rails_version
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
