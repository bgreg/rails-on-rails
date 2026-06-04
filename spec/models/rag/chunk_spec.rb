require "rails_helper"

RSpec.describe Rag::Chunk, type: :model do
  it { is_expected.to belong_to(:document) }
  it { is_expected.to belong_to(:source) }
  it { is_expected.to validate_presence_of(:content_type) }
  it { is_expected.to validate_presence_of(:chunk_kind) }
  it { is_expected.to validate_presence_of(:body) }

  it "prepends the annotation to the body for embedding when annotated" do
    chunk = build(:rag_chunk, :code, body: "def x; end", annotation: "# method: x")
    expect(chunk.embedding_input).to eq("# method: x\ndef x; end")
  end

  it "embeds just the body when there is no annotation" do
    chunk = build(:rag_chunk, :code, body: "def x; end", annotation: nil)
    expect(chunk.embedding_input).to eq("def x; end")
  end

  it "builds a citation string from provenance for a code chunk" do
    source = build(:rag_source, locator: "https://github.com/rails/rails", ref: "v7.1.5")
    document = build(:rag_document, source: source, path: "activerecord/lib/active_record/base.rb")
    chunk = build(:rag_chunk, :code, source: source, document: document,
                  start_line: 10, end_line: 20)
    expect(chunk.citation).to eq("rails/rails@v7.1.5 activerecord/lib/active_record/base.rb:10-20")
  end

  it "builds a citation string for a guide chunk" do
    source = build(:rag_source, source_type: "rails_guide", library_version: "7.1")
    document = build(:rag_document, source: source, path: "active_record_querying", doc_type: "markdown_guide")
    chunk = build(:rag_chunk, :text, source: source, document: document,
                  chunk_kind: "guide_section", heading_path: "Conditions > Hash Conditions")
    expect(chunk.citation).to eq("Guide v7.1 active_record_querying > Conditions > Hash Conditions")
  end

  it "labels a ruby_reference citation with its version" do
    source = build(:rag_source, source_type: "ruby_reference", locator: "https://x",
                   ref: "ruby2.7", library_version: "2.7.0")
    document = build(:rag_document, source: source, path: "language.md", doc_type: "ruby_reference")
    chunk = build(:rag_chunk, :text, source: source, document: document, heading_path: "Keywords")
    expect(chunk.citation).to eq("Ruby Reference 2.7.0 language.md > Keywords")
  end
end
