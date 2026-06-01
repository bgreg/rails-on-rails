module Rag
  class Chunk < ApplicationRecord
    belongs_to :document
    belongs_to :source
    has_one :code_embedding, dependent: :destroy
    has_one :doc_embedding, dependent: :destroy

    validates :content_type, :chunk_kind, :body, presence: true
    validates :content_type, inclusion: { in: %w[code text] }

    def citation
      if content_type == "code"
        "#{source.citation_label} #{document.path}:#{start_line}-#{end_line}"
      else
        "#{source.citation_label} #{document.path} > #{heading_path}"
      end
    end
  end
end
