require "rails_helper"
require "rag/retrieval/retriever"

RSpec.describe Rag::Chat::PromptBuilder do
  it "builds a context block listing each retrieved chunk with its citation" do
    chunk = create(:rag_chunk, :code, body: "def has_many; end", start_line: 10, end_line: 12)
    hits = [Rag::Retrieval::Hit.new(chunk: chunk, score: 0.9)]
    builder = described_class.new(question: "How is has_many defined?", hits: hits)

    expect(builder.context_block).to include("def has_many; end")
    expect(builder.context_block).to include(chunk.citation)
    expect(builder.context_block).to include("How is has_many defined?")
  end

  it "exposes system instructions that require citing sources" do
    builder = described_class.new(question: "q", hits: [])
    expect(builder.system_instructions).to match(/cite/i)
  end
end
