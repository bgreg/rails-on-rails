require "rails_helper"

# Full local end-to-end: real headless Chrome + real retrieval + real local Ollama generation.
# Requires Postgres, Ollama (:11434), and the code sidecar (:8081) running.
RSpec.describe "Chat end-to-end", type: :system do
  def seed_corpus!
    source = create(:rag_source, source_type: "github_repo",
                    locator: "https://github.com/rails/rails", ref: "v8.0.2",
                    library_version: "8.0.2", ecosystem: "gems")
    document = create(:rag_document, source: source,
                      path: "activemodel/lib/active_model/validations/presence.rb", doc_type: "ruby_source")
    create(:rag_chunk, :code, source: source, document: document,
           body: "# Active Record validates the presence of an attribute on a record.\n" \
                 "def validate_each(record, attr_name, value)\n" \
                 "  record.errors.add(attr_name, :blank) if value.blank?\nend",
           symbol_metadata: { "method_name" => "validate_each",
                              "nesting" => "ActiveModel::Validations::PresenceValidator", "visibility" => "public" },
           start_line: 8, end_line: 12)
  end

  it "fills the input from an example chip without a page reload (JavaScript)" do
    visit "/"
    click_button "What does has_many :through do?"
    expect(page).to have_field("Message", with: "What does has_many :through do?")
  end

  it "answers a question with a real grounded answer and line-cited sources" do
    seed_corpus!
    visit "/"
    fill_in "Message", with: "How does Active Record validate presence of an attribute?"
    click_button "Ask"

    using_wait_time(150) do
      expect(page).to have_css("article.msg--user", text: /presence/i)
      expect(page).to have_css("article.msg--assistant .prose", text: /\S/)
      expect(page).to have_css(".sources .source")
    end
    expect(page).to have_content("rails/rails")
  end

  it "submits with the Ctrl/Cmd+Enter keyboard shortcut (Stimulus) and answers" do
    seed_corpus!
    visit "/"
    fill_in "Message", with: "How does Active Record validate presence of an attribute?"
    find_field("Message").send_keys(%i[control return])

    using_wait_time(150) do
      expect(page).to have_css("article.msg--assistant .prose", text: /\S/)
    end
  end
end
