FactoryBot.define do
  factory :rag_source, class: "Rag::Source" do
    source_type { "github_repo" }
    locator { "https://github.com/rails/rails" }
    ref { "v7.1.5" }
    library_version { "7.1.5" }
    ecosystem { "gems" }
  end

  factory :rag_document, class: "Rag::Document" do
    association :source, factory: :rag_source
    path { "activerecord/lib/active_record/base.rb" }
    doc_type { "ruby_source" }
  end

  factory :rag_chunk, class: "Rag::Chunk" do
    association :document, factory: :rag_document
    source { document.source }
    body { "def example; end" }
    library_version { "7.1.5" }
    ecosystem { "gems" }

    trait :code do
      content_type { "code" }
      chunk_kind { "method" }
      start_line { 1 }
      end_line { 2 }
      symbol_metadata { { "method_name" => "example", "visibility" => "public" } }
    end

    trait :text do
      content_type { "text" }
      chunk_kind { "guide_section" }
      heading_path { "Section" }
    end
  end

  factory :rag_conversation, class: "Rag::Conversation"

  factory :rag_message, class: "Rag::Message" do
    association :conversation, factory: :rag_conversation
    role { "user" }
    content { "hello" }
  end
end
