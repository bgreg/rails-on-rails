require "rails_helper"

RSpec.describe Rag::Embedding::OllamaAdapter do
  subject(:adapter) { described_class.new(model: "mxbai-embed-large", dimensions: 1024) }

  it "POSTs to /api/embed and returns the embeddings" do
    conn = instance_double(Faraday::Connection)
    response = instance_double(Faraday::Response, success?: true,
                               body: { "embeddings" => [ [ 0.1 ] * 1024, [ 0.2 ] * 1024 ] })
    allow(Faraday).to receive(:new).and_return(conn)
    expect(conn).to receive(:post).with("/api/embed").and_return(response)

    expect(adapter.embed([ "a", "b" ])).to eq([ [ 0.1 ] * 1024, [ 0.2 ] * 1024 ])
  end

  it "reports model and dimensions" do
    expect(adapter.model).to eq("mxbai-embed-large")
    expect(adapter.dimensions).to eq(1024)
  end

  it "reads the model digest from /api/tags as the version" do
    conn = instance_double(Faraday::Connection)
    tags = instance_double(Faraday::Response, success?: true,
                           body: { "models" => [ { "name" => "mxbai-embed-large:latest", "digest" => "468836162de7f81e041abc" } ] })
    allow(Faraday).to receive(:new).and_return(conn)
    allow(conn).to receive(:get).with("/api/tags").and_return(tags)

    expect(adapter.version).to eq("468836162de7f81e041")
  end

  it "wraps connection errors in Rag::Embedding::Error" do
    conn = instance_double(Faraday::Connection)
    allow(Faraday).to receive(:new).and_return(conn)
    allow(adapter).to receive(:sleep)
    allow(conn).to receive(:post).and_raise(Faraday::ConnectionFailed.new("down"))

    expect { adapter.embed([ "x" ]) }.to raise_error(Rag::Embedding::Error, /down/)
  end

  it "retries a transient timeout and succeeds on a later attempt" do
    conn = instance_double(Faraday::Connection)
    response = instance_double(Faraday::Response, success?: true,
                               body: { "embeddings" => [ [ 0.3 ] * 1024 ] })
    allow(Faraday).to receive(:new).and_return(conn)
    allow(adapter).to receive(:sleep)
    attempts = 0
    allow(conn).to receive(:post) do
      attempts += 1
      raise Net::ReadTimeout if attempts < 3

      response
    end

    expect(adapter.embed([ "x" ])).to eq([ [ 0.3 ] * 1024 ])
    expect(attempts).to eq(3)
  end

  it "raises Rag::Embedding::Error after exhausting retries on a persistent timeout" do
    conn = instance_double(Faraday::Connection)
    allow(Faraday).to receive(:new).and_return(conn)
    allow(adapter).to receive(:sleep)
    call_count = 0
    allow(conn).to receive(:post) do
      call_count += 1
      raise Net::ReadTimeout
    end

    expect { adapter.embed([ "x" ]) }.to raise_error(Rag::Embedding::Error)
    expect(call_count).to eq(Rag::Embedding::OllamaAdapter::MAX_ATTEMPTS)
  end
end
