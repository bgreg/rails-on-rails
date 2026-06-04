require "rails_helper"

RSpec.describe "Asking Rails questions", type: :system do
  let!(:chunk) do
    source = create(:rag_source, source_type: "github_repo", locator: "https://github.com/rails/rails",
                    ref: "v7.1.5", library_version: "7.1.5", ecosystem: "gems")
    document = create(:rag_document, source: source, path: "activerecord/lib/active_record/associations.rb",
                      doc_type: "ruby_source")
    create(:rag_chunk, :code, document: document, source: source,
           body: "def has_many(name, scope = nil, **options, &extension); end",
           symbol_metadata: { "method_name" => "has_many", "visibility" => "public" },
           start_line: 1520, end_line: 1525, library_version: "7.1.5", ecosystem: "gems")
  end

  before do
    driven_by(:rack_test)
    retriever = instance_double(Rag::Retrieval::Retriever)
    allow(Rag::Retrieval::Retriever).to receive(:new).and_return(retriever)
    allow(retriever).to receive(:retrieve).and_return([ Rag::Retrieval::Hit.new(chunk: chunk, score: 0.9) ])
    chat = instance_double(RubyLLM::Chat)
    allow(RubyLLM).to receive(:chat).and_return(chat)
    allow(chat).to receive(:with_instructions).and_return(chat)
    allow(chat).to receive(:ask).and_return(double(content: "The has_many macro is defined in associations."))
  end

  it "answers with a cited source" do
    visit "/conversations/new"
    fill_in "Message", with: "How is has_many defined?"
    click_button "Ask"

    expect(page).to have_content("has_many")
    expect(page).to have_content("rails/rails@v7.1.5")
    expect(page).to have_content("associations.rb:1520-1525")
  end
end
