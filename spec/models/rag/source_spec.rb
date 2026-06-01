require "rails_helper"

RSpec.describe Rag::Source, type: :model do
  it { is_expected.to have_many(:documents).dependent(:destroy) }
  it { is_expected.to validate_presence_of(:source_type) }
  it { is_expected.to validate_presence_of(:locator) }

  it "exposes a human citation locator" do
    source = build(:rag_source, locator: "https://github.com/rails/rails", ref: "v7.1.5")
    expect(source.citation_label).to eq("rails/rails@v7.1.5")
  end
end
