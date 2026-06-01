module Rag
  module Retrieval
    Hit = Struct.new(:chunk, :score, keyword_init: true)
  end
end
