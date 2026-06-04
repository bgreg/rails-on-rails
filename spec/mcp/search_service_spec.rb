require "rails_helper"
require Rails.root.join("mcp/search_service")

RSpec.describe RagMcp::SearchService do
  subject(:service) { described_class.new(retriever: retriever) }

  let(:retriever) { instance_double(Rag::Retrieval::Retriever) }

  def hit(citation:, body:, version:, content_type:)
    chunk = instance_double(Rag::Chunk, citation: citation, body: body,
                            rails_version: version, content_type: content_type)
    Rag::Retrieval::Hit.new(chunk: chunk, score: nil)
  end

  it "builds a Query from the params and shapes the hits with provenance" do
    captured = nil
    allow(retriever).to receive(:retrieve) do |query|
      captured = query
      [ hit(citation: "rails/rails@v8.1.3 activerecord/lib/x.rb:1-3", body: "def x; end",
            version: "8.1", content_type: "code") ]
    end

    result = service.call(query: "presence validation", rails_version: "8.1", content_type: "code", limit: 5)

    expect(captured.text).to eq("presence validation")
    expect(captured.rails_version).to eq("8.1")
    expect(captured.content_types).to eq([ "code" ])
    expect(captured.limit).to eq(5)

    expect(result[:count]).to eq(1)
    expect(result[:results].first).to include(
      citation: "rails/rails@v8.1.3 activerecord/lib/x.rb:1-3",
      rails_version: "8.1", content_type: "code", body: "def x; end"
    )
  end

  it "treats blank filters as nil and clamps the limit to the max" do
    captured = nil
    allow(retriever).to receive(:retrieve) { |q| captured = q; [] }

    service.call(query: "x", rails_version: "", content_type: "", limit: 999)

    expect(captured.rails_version).to be_nil
    expect(captured.content_types).to eq(%w[code text])
    expect(captured.limit).to eq(described_class::MAX_LIMIT)
  end

  it "defaults the limit when not provided" do
    captured = nil
    allow(retriever).to receive(:retrieve) { |q| captured = q; [] }

    service.call(query: "x")

    expect(captured.limit).to eq(described_class::DEFAULT_LIMIT)
  end
end
