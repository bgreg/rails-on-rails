module Rag
  class MessageCitation < ApplicationRecord
    belongs_to :message
    belongs_to :chunk
  end
end
