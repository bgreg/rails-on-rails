module Rag
  module Embedding
    Result = Struct.new(:vectors, :model, :dimensions, :version, keyword_init: true)
  end
end
