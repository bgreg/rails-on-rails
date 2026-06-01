module Rag
  class DocEmbedding < ApplicationRecord
    belongs_to :chunk
    has_neighbors :embedding
  end
end
