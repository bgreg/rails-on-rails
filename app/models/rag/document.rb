module Rag
  class Document < ApplicationRecord
    belongs_to :source
    has_many :chunks, dependent: :destroy
    validates :path, :doc_type, presence: true
  end
end
