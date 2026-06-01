require "rails_helper"

RSpec.describe Rag::Retrieval::Query do
  it "defaults to searching both content types" do
    q = described_class.new(text: "how does has_many work?")
    expect(q.content_types).to contain_exactly("code", "text")
  end

  it "honors an explicit content_type filter" do
    q = described_class.new(text: "x", content_type: "code")
    expect(q.content_types).to eq([ "code" ])
  end
end
