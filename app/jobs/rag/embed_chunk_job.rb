module Rag
  class EmbedChunkJob < ApplicationJob
    queue_as :default
    retry_on Rag::Embedding::Error, wait: :polynomially_longer, attempts: 5

    def perform(chunk_id)
      chunk = Rag::Chunk.find_by(id: chunk_id)
      return unless chunk

      result = Rag::Embedding::Router.default.embed([ chunk.body ], content_type: chunk.content_type)
      vector = result.vectors.first

      record = embedding_record_for(chunk)
      record.embedding = vector
      record.save!

      chunk.update!(embedding_model: result.model, embedding_dims: result.dimensions,
                    token_count: chunk.body.split.size)
    end

    private

    def embedding_record_for(chunk)
      if chunk.content_type == "code"
        Rag::CodeEmbedding.find_or_initialize_by(chunk_id: chunk.id)
      else
        Rag::DocEmbedding.find_or_initialize_by(chunk_id: chunk.id)
      end
    end
  end
end
