module Rag
  class Message < ApplicationRecord
    belongs_to :conversation
    has_many :citations, class_name: "Rag::MessageCitation", dependent: :destroy
    validates :role, inclusion: { in: %w[user assistant system] }
  end
end
