require "rails_helper"

RSpec.describe Rag::Embedding::VoyageAdapter do
  subject(:adapter) { described_class.new(api_key: "test-key") }

  it "POSTs texts to the Voyage embeddings endpoint and returns vectors" do
    body = { "data" => [ { "embedding" => [ 0.1 ] * 1024 }, { "embedding" => [ 0.2 ] * 1024 } ] }
    conn = instance_double(Faraday::Connection)
    response = instance_double(Faraday::Response, success?: true, body: body)
    allow(Faraday).to receive(:new).and_return(conn)
    expect(conn).to receive(:post).and_return(response)

    result = adapter.embed([ "def a; end", "def b; end" ])
    expect(result).to eq([ [ 0.1 ] * 1024, [ 0.2 ] * 1024 ])
  end

  it "reports model and dimensions" do
    expect(adapter.model).to eq("voyage-code-3")
    expect(adapter.dimensions).to eq(1024)
  end

  it "raises a Rag::Embedding::Error on a non-success response" do
    conn = instance_double(Faraday::Connection)
    response = instance_double(Faraday::Response, success?: false, status: 422)
    allow(Faraday).to receive(:new).and_return(conn)
    allow(conn).to receive(:post).and_return(response)
    expect { adapter.embed([ "x" ]) }.to raise_error(Rag::Embedding::Error, /422/)
  end

  it "wraps Faraday connection errors in Rag::Embedding::Error" do
    conn = instance_double(Faraday::Connection)
    allow(Faraday).to receive(:new).and_return(conn)
    allow(conn).to receive(:post).and_raise(Faraday::ConnectionFailed.new("down"))
    expect { adapter.embed([ "x" ]) }.to raise_error(Rag::Embedding::Error, /down/)
  end
end
