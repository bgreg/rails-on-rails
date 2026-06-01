require "rails_helper"

RSpec.describe Rag::EmbedChunkJob, type: :job do
  let(:dims) { Rag::Config.code_embed_dims }
  let(:chunk) { create(:rag_chunk, :code, body: "def spin; end") }
  let(:router) { instance_double(Rag::Embedding::Router) }

  before do
    allow(Rag::Embedding::Router).to receive(:default).and_return(router)
    allow(router).to receive(:embed)
      .with([ chunk.body ], content_type: "code", input_type: "document")
      .and_return(Rag::Embedding::Result.new(vectors: [ [ 0.5 ] * dims ], model: "nomic-ai/nomic-embed-code",
                                             dimensions: dims, version: "digest123"))
  end

  it "stores the embedding as a variant row with model, version, and dims" do
    described_class.perform_now([ chunk.id ])
    embedding = Rag::CodeEmbedding.find_by(chunk_id: chunk.id, embed_model: "nomic-ai/nomic-embed-code",
                                           embed_model_version: "digest123")
    expect(embedding.embedding.size).to eq(dims)
    expect(embedding.embed_dims).to eq(dims)
  end

  it "is idempotent per variant: re-running does not duplicate the row" do
    described_class.perform_now([ chunk.id ])
    described_class.perform_now([ chunk.id ])
    expect(Rag::CodeEmbedding.where(chunk_id: chunk.id, embed_model: "nomic-ai/nomic-embed-code",
                                    embed_model_version: "digest123").count).to eq(1)
  end

  it "no-ops when no chunks exist" do
    expect { described_class.perform_now([ -1 ]) }.not_to raise_error
  end
end
