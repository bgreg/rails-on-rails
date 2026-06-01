require "rails_helper"

RSpec.describe Rag::Import::GithubSource do
  subject(:source) { described_class.new("v7.1.5") }

  it "derives the rails_version from the tag" do
    expect(source.rails_version).to eq("7.1")
  end

  it "exposes the rails/rails locator" do
    expect(source.locator).to eq("https://github.com/rails/rails")
  end

  it "computes a stable content_hash from the ref" do
    expect(source.content_hash).to eq(described_class.new("v7.1.5").content_hash)
    expect(source.content_hash).not_to eq(described_class.new("v8.0.2").content_hash)
  end
end
