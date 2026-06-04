require "rails_helper"

RSpec.describe Rag::Import::RubyRefBranches do
  it "keeps only ruby<MAJOR.MINOR> branch names" do
    allow(described_class).to receive(:fetch_names).and_return(%w[master ruby2.6 ruby2.7 gh-pages])
    expect(described_class.versioned).to eq(%w[ruby2.6 ruby2.7])
  end
end
