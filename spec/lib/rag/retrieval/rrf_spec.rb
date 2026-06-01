require "rails_helper"

RSpec.describe Rag::Retrieval::RRF do
  it "fuses ranked id lists with reciprocal rank fusion" do
    vector_ranking = [ 10, 20, 30 ]
    keyword_ranking = [ 20, 40, 10 ]
    fused = described_class.fuse([ vector_ranking, keyword_ranking ], k: 60)
    expect(fused.first).to eq(20)
    expect(fused).to include(10, 30, 40)
  end
end
