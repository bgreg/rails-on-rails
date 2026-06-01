require "rails_helper"

RSpec.describe "Asking Rails questions", type: :system do
  before do
    driven_by(:rack_test)
    # A chunk with known provenance, embedded via a stub embedder (configured in later tasks).
    source = create(:rag_source, source_type: "github_repo", locator: "https://github.com/rails/rails",
                    ref: "v7.1.5", rails_version: "7.1")
    document = create(:rag_document, source: source, path: "activerecord/lib/active_record/associations.rb",
                      doc_type: "ruby_source")
    create(:rag_chunk, :code, document: document, source: source,
           body: "def has_many(name, scope = nil, **options, &extension); end",
           symbol_metadata: { "method_name" => "has_many", "visibility" => "public" },
           start_line: 1520, end_line: 1525, rails_version: "7.1")
  end

  it "answers with a cited source" do
    visit "/conversations/new"
    fill_in "Message", with: "How is has_many defined?"
    click_button "Ask"

    expect(page).to have_content("has_many")            # the answer
    expect(page).to have_content("rails/rails@v7.1.5")  # the citation locator
    expect(page).to have_content("associations.rb:1520-1525")
  end
end
