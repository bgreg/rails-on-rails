require "rails_helper"

RSpec.describe Rag::EmbedChunkJob, type: :job do
  let(:dims) { Rag::Config.code_embed_dims }
  let(:chunk) { create(:rag_chunk, :code, body: "def spin; end") }
  let(:router) { instance_double(Rag::Embedding::Router) }

  before do
    allow(Rag::Embedding::Router).to receive(:default).and_return(router)
    allow(router).to receive(:embed)
      .with([ chunk.body ], content_type: "code")
      .and_return(Rag::Embedding::Result.new(vectors: [ [ 0.5 ] * dims ], model: "mxbai-embed-large",
                                             dimensions: dims, version: "digest123"))
  end

  it "creates the code embedding and records model, version, and dims on the vector row" do
    described_class.perform_now(chunk.id)
    embedding = chunk.reload.code_embedding
    expect(embedding.embedding.size).to eq(dims)
    expect(embedding.embed_model).to eq("mxbai-embed-large")
    expect(embedding.embed_model_version).to eq("digest123")
    expect(embedding.embed_dims).to eq(dims)
  end

  it "is idempotent: re-running does not duplicate the embedding" do
    described_class.perform_now(chunk.id)
    described_class.perform_now(chunk.id)
    expect(Rag::CodeEmbedding.where(chunk_id: chunk.id).count).to eq(1)
  end

  it "no-ops when the chunk no longer exists" do
    expect { described_class.perform_now(-1) }.not_to raise_error
  end
end
