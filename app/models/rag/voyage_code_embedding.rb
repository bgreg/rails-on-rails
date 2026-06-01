module Rag
  class VoyageCodeEmbedding < ApplicationRecord
    belongs_to :chunk
    has_neighbors :embedding
  end
end
