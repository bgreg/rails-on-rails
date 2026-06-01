require "rails_helper"

RSpec.describe Rag::Embedding::Router do
  let(:code_adapter) { instance_double(Rag::Embedding::VoyageAdapter, model: "voyage-code-3", dimensions: 1024) }
  let(:text_adapter) { instance_double(Rag::Embedding::OpenAIAdapter, model: "text-embedding-3-small", dimensions: 1536) }
  subject(:router) { described_class.new(code: code_adapter, text: text_adapter) }

  it "routes code content to the code adapter" do
    expect(code_adapter).to receive(:embed).with([ "def x; end" ]).and_return([ [ 0.1 ] * 1024 ])
    result = router.embed([ "def x; end" ], content_type: "code")
    expect(result.vectors).to eq([ [ 0.1 ] * 1024 ])
    expect(result.model).to eq("voyage-code-3")
    expect(result.dimensions).to eq(1024)
  end

  it "routes text content to the text adapter" do
    expect(text_adapter).to receive(:embed).with([ "hello" ]).and_return([ [ 0.2 ] * 1536 ])
    result = router.embed([ "hello" ], content_type: "text")
    expect(result.model).to eq("text-embedding-3-small")
    expect(result.dimensions).to eq(1536)
  end

  it "raises on unknown content type" do
    expect { router.embed([ "x" ], content_type: "video") }.to raise_error(ArgumentError)
  end
end
