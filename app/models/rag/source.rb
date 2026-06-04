module Rag
  class Source < ApplicationRecord
    has_many :documents, dependent: :destroy
    has_many :chunks, dependent: :destroy

    validates :source_type, :locator, presence: true

    def citation_label
      case source_type
      when "github_repo" then "#{repo_short}@#{ref}"
      when "rails_guide" then "Guide v#{library_version}"
      when "ruby_release" then "Ruby #{ref}"
      when "ruby_reference" then "Ruby Reference #{library_version}"
      when "ruby_changes" then "Ruby Changes"
      else locator
      end
    end

    def repo_short
      locator.split("/").last(2).join("/")
    end
  end
end
