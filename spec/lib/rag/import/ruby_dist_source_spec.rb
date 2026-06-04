require "rails_helper"

RSpec.describe Rag::Import::RubyDistSource do
  subject(:source) do
    described_class.new(Rag::Import::RubyVersions::Release.new(
      version: "4.0.5", url: "https://example.com/ruby.tar.gz", sha256: "abc"
    ))
  end

  let(:fixture) { Rails.root.join("spec/fixtures/files/mini_ruby").to_s }

  before { allow(source).to receive(:extract_dir).and_return(fixture) }

  it "reports ruby-lang provenance and a three-place library_version" do
    expect(source.ecosystem).to eq("ruby-lang")
    expect(source.library_version).to eq("4.0.5")
    expect(source.ref).to eq("4.0.5")
  end

  it "selects core and ext C files, excluding tests and generated files" do
    names = source.c_files.map { |f| source.relative_path(f) }
    expect(names).to include("string.c", "ext/json/parser.c")
    expect(names).not_to include("parse.c")
  end

  it "selects lib and ext Ruby, excluding tests" do
    names = source.ruby_files.map { |f| source.relative_path(f) }
    expect(names).to include("lib/set.rb")
    expect(names).not_to include("test/test_string.rb")
  end

  it "selects doc files" do
    names = source.doc_files.map { |f| source.relative_path(f) }
    expect(names).to include("doc/syntax.rdoc")
  end

  it "exposes three ingestion groups with doc_types in order" do
    expect(source.ingestion_groups.map { |g| g[:doc_type] }).to eq(%w[c_source ruby_source ruby_doc])
  end
end
