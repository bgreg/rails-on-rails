require "rails_helper"

RSpec.describe Rag::Embedding::Stores do
  it "routes code + voyage to the voyage code table" do
    expect(described_class.for(content_type: "code", provider: "voyage")).to eq(Rag::VoyageCodeEmbedding)
  end

  it "routes code + nomic to the default code table" do
    expect(described_class.for(content_type: "code", provider: "nomic")).to eq(Rag::CodeEmbedding)
  end

  it "routes text to the doc table regardless of provider" do
    expect(described_class.for(content_type: "text", provider: "voyage")).to eq(Rag::DocEmbedding)
  end
end
