require "rails_helper"

RSpec.describe Rag::Import::GithubSource do
  subject(:source) { described_class.new("v7.1.5") }

  it "derives a three-place library_version from the tag" do
    expect(source.library_version).to eq("7.1.5")
  end

  it "reports the gems ecosystem" do
    expect(source.ecosystem).to eq("gems")
  end

  it "exposes the rails/rails locator" do
    expect(source.locator).to eq("https://github.com/rails/rails")
  end

  it "computes a stable content_hash from the ref" do
    expect(source.content_hash).to eq(described_class.new("v7.1.5").content_hash)
    expect(source.content_hash).not_to eq(described_class.new("v8.0.2").content_hash)
  end

  it "excludes test, dummy, and fixture files from ruby_files" do
    source = described_class.new("v7.1.5")
    allow(source).to receive(:extract_dir).and_return(Rails.root.join("spec/fixtures/files/mini_repo").to_s)
    names = source.ruby_files.map { |f| File.basename(f) }
    expect(names).to include("widget.rb")
    expect(names).not_to include("widget_test.rb")
  end
end
