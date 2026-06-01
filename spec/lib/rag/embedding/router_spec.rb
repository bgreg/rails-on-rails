require "rails_helper"

RSpec.describe Rag::Embedding::Router do
  let(:code_adapter) do
    instance_double(Rag::Embedding::OllamaAdapter, model: "mxbai-embed-large", dimensions: 1024, version: "abc123")
  end
  let(:text_adapter) do
    instance_double(Rag::Embedding::OllamaAdapter, model: "nomic-embed-text", dimensions: 768, version: "def456")
  end
  subject(:router) { described_class.new(code: code_adapter, text: text_adapter) }

  it "routes code content to the code adapter and carries model/dims/version" do
    expect(code_adapter).to receive(:embed).with([ "def x; end" ], input_type: "document").and_return([ [ 0.1 ] * 1024 ])
    result = router.embed([ "def x; end" ], content_type: "code")
    expect(result.vectors).to eq([ [ 0.1 ] * 1024 ])
    expect(result.model).to eq("mxbai-embed-large")
    expect(result.dimensions).to eq(1024)
    expect(result.version).to eq("abc123")
  end

  it "routes text content to the text adapter" do
    expect(text_adapter).to receive(:embed).with([ "hello" ], input_type: "document").and_return([ [ 0.2 ] * 768 ])
    result = router.embed([ "hello" ], content_type: "text")
    expect(result.model).to eq("nomic-embed-text")
    expect(result.dimensions).to eq(768)
    expect(result.version).to eq("def456")
  end

  it "raises on unknown content type" do
    expect { router.embed([ "x" ], content_type: "video") }.to raise_error(ArgumentError)
  end
end
