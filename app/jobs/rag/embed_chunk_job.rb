module Rag
  class EmbedChunkJob < ApplicationJob
    queue_as :default
    retry_on Rag::Embedding::Error, wait: :polynomially_longer, attempts: 5

    def perform(chunk_ids, code_provider: nil)
      chunks = Rag::Chunk.where(id: Array(chunk_ids)).to_a
      return if chunks.empty?

      router = code_provider ? Rag::Embedding::Router.build(code_provider: code_provider) : Rag::Embedding::Router.default

      chunks.group_by(&:content_type).each do |content_type, group|
        store_class = Rag::Embedding::Stores.for(content_type: content_type, provider: code_provider)
        result = router.embed(group.map(&:embedding_input), content_type: content_type, input_type: "document")
        group.each_with_index { |chunk, index| store(store_class, chunk, result, result.vectors[index]) }
      end
    end

    private

    def store(store_class, chunk, result, vector)
      record = store_class.find_or_initialize_by(chunk_id: chunk.id, embed_model: result.model,
                                                 embed_model_version: result.version)
      record.embedding = vector
      record.embed_dims = result.dimensions
      record.save!
      chunk.update!(token_count: chunk.body.split.size)
    end
  end
end
