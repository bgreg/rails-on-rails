require "rails_helper"

RSpec.describe Rag::Retrieval::Retriever do
  let(:router) { instance_double(Rag::Embedding::Router) }
  let(:dims) { Rag::Config.code_embed_dims }
  subject(:retriever) { described_class.new(embedder: router) }

  let!(:target) do
    chunk = create(:rag_chunk, :code, body: "def has_many(name); end",
                   symbol_metadata: { "method_name" => "has_many" })
    Rag::CodeEmbedding.create!(chunk: chunk, embedding: [ 0.9 ] + [ 0.0 ] * (dims - 1),
                               embed_model: "test-code", embed_model_version: "v1", embed_dims: dims)
    chunk
  end

  let!(:distractor) do
    chunk = create(:rag_chunk, :code, body: "def to_json; end")
    Rag::CodeEmbedding.create!(chunk: chunk, embedding: [ 0.0, 0.9 ] + [ 0.0 ] * (dims - 2),
                               embed_model: "test-code", embed_model_version: "v1", embed_dims: dims)
    chunk
  end

  before do
    allow(router).to receive(:embed)
      .with([ "has_many association" ], content_type: "code", input_type: "query")
      .and_return(Rag::Embedding::Result.new(vectors: [ [ 0.9 ] + [ 0.0 ] * (dims - 1) ],
                                             model: "test-code", dimensions: dims, version: "v1"))
  end

  it "returns the nearest code chunk first, carrying provenance" do
    query = Rag::Retrieval::Query.new(text: "has_many association", content_type: "code")
    results = retriever.retrieve(query)
    expect(results.first.chunk).to eq(target)
    expect(results.first.chunk.citation).to include("rails/rails@v7.1.5")
  end
end
