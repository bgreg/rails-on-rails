module Rag
  class Chunk < ApplicationRecord
    belongs_to :document
    belongs_to :source
    has_many :code_embeddings, dependent: :destroy
    has_many :voyage_code_embeddings, dependent: :destroy
    has_many :doc_embeddings, dependent: :destroy

    validates :content_type, :chunk_kind, :body, presence: true
    validates :content_type, inclusion: { in: %w[code text] }

    def embedding_input
      [ annotation, prose_comment, body ].reject(&:blank?).join("\n")
    end

    def prose_comment
      return nil if prose_annotation.blank?

      tag = prose_source.present? ? " (source: #{prose_source})" : ""
      "# summary#{tag}: #{prose_annotation}"
    end

    def citation
      if content_type == "code"
        "#{source.citation_label} #{document.path}:#{start_line}-#{end_line}"
      else
        "#{source.citation_label} #{document.path} > #{heading_path}"
      end
    end
  end
end
