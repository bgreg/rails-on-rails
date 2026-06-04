require "rails_helper"
require Rails.root.join("mcp/app")

RSpec.describe "RagMcp tools" do
  let(:retriever) { instance_double(Rag::Retrieval::Retriever) }

  before { allow(Rag::Retrieval::Retriever).to receive(:new).and_return(retriever) }

  def chunk_hit
    chunk = instance_double(Rag::Chunk, citation: "rails/rails@v8.1.3 activerecord/lib/x.rb:1-3",
                            body: "def validates_presence; end", library_version: "8.1.3",
                            ecosystem: "gems", content_type: "code")
    Rag::Retrieval::Hit.new(chunk: chunk, score: nil)
  end

  describe RagMcp::Tools::SearchRailsKnowledge do
    it "returns a successful MCP response carrying the provenance text" do
      allow(retriever).to receive(:retrieve).and_return([ chunk_hit ])

      response = described_class.call(query: "presence validation", server_context: nil)

      expect(response).to be_a(MCP::Tool::Response)
      expect(response.error?).to be(false)
      text = response.content.first[:text]
      expect(text).to include("rails/rails@v8.1.3 activerecord/lib/x.rb:1-3")
      expect(text).to include("def validates_presence; end")
    end

    it "returns an actionable error response when an embedding service is unreachable" do
      allow(retriever).to receive(:retrieve).and_raise(Rag::Embedding::Error, "Net::ReadTimeout")

      response = described_class.call(query: "x", server_context: nil)

      expect(response.error?).to be(true)
      expect(response.content.first[:text]).to match(/sidecar|8081|Ollama|unreachable/i)
    end

    it "tolerates unexpected extra arguments" do
      allow(retriever).to receive(:retrieve).and_return([])
      expect { described_class.call(query: "x", bogus: "y", server_context: nil) }.not_to raise_error
    end
  end

  describe RagMcp::Tools::ListCorpusVersions do
    it "lists the corpus ecosystems and versions with chunk counts" do
      allow(Rag::Chunk).to receive(:group).with(:ecosystem, :library_version).and_return(
        instance_double(ActiveRecord::Relation,
                        count: { [ "gems", "8.1.3" ] => 20251, [ "gems", "7.2.0" ] => 19476 })
      )

      response = described_class.call(server_context: nil)

      expect(response.error?).to be(false)
      text = response.content.first[:text]
      expect(text).to include("gems 8.1.3")
      expect(text).to include("20251")
    end
  end
end
