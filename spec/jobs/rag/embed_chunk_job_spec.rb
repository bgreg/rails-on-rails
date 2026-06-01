require "rails_helper"

RSpec.describe Rag::EmbedChunkJob, type: :job do
  let(:chunk) { create(:rag_chunk, :code, body: "def spin; end") }
  let(:router) { instance_double(Rag::Embedding::Router) }

  before do
    allow(Rag::Embedding::Router).to receive(:default).and_return(router)
    allow(router).to receive(:embed)
      .with([ chunk.body ], content_type: "code")
      .and_return(Rag::Embedding::Result.new(vectors: [ [ 0.5 ] * 1024 ], model: "voyage-code-3", dimensions: 1024))
  end

  it "creates the code embedding and records the model on the chunk" do
    described_class.perform_now(chunk.id)
    expect(chunk.reload.embedding_model).to eq("voyage-code-3")
    expect(chunk.code_embedding.embedding.size).to eq(1024)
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
