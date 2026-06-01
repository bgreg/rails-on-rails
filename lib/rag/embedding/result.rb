module Rag
  module Embedding
    Result = Struct.new(:vectors, :model, :dimensions, keyword_init: true)
  end
end
