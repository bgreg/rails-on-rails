module Rag
  class CodeEmbedding < ApplicationRecord
    belongs_to :chunk
    has_neighbors :embedding
  end
end
