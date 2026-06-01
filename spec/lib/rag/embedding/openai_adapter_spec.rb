require "rails_helper"

RSpec.describe Rag::Embedding::OpenAIAdapter do
  subject(:adapter) { described_class.new }

  it "calls RubyLLM.embed with the text model and returns vectors" do
    fake = double(vectors: [ [ 0.1, 0.2 ], [ 0.3, 0.4 ] ])
    expect(RubyLLM).to receive(:embed)
      .with(%w[a b], model: "text-embedding-3-small").and_return(fake)
    expect(adapter.embed(%w[a b])).to eq([ [ 0.1, 0.2 ], [ 0.3, 0.4 ] ])
  end

  it "reports model and dimensions" do
    expect(adapter.model).to eq("text-embedding-3-small")
    expect(adapter.dimensions).to eq(1536)
  end

  it "wraps provider errors in Rag::Embedding::Error" do
    allow(RubyLLM).to receive(:embed).and_raise(RuntimeError, "openai boom")
    expect { adapter.embed([ "a" ]) }.to raise_error(Rag::Embedding::Error, /openai boom/)
  end
end
