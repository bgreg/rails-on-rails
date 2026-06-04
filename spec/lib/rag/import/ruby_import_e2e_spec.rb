require "rails_helper"

RSpec.describe "Ruby distribution import (E2E)", type: :model do
  before { allow(Rag::EmbedChunkJob).to receive(:perform_later) }

  let(:release) do
    Rag::Import::RubyVersions::Release.new(version: "4.0.5", url: "https://example.com/ruby.tar.gz", sha256: nil)
  end

  let(:source) do
    Rag::Import::RubyDistSource.new(release).tap do |s|
      allow(s).to receive(:extract_dir).and_return(Rails.root.join("spec/fixtures/files/mini_ruby_c").to_s)
    end
  end

  it "imports C and Ruby chunks tagged ruby-lang at the resolved version" do
    run = Rag::Import::Pipeline.new(source).import!

    expect(run).to be_completed
    chunks = Rag::Chunk.where(ecosystem: "ruby-lang")
    expect(chunks.where(content_type: "code").pluck(:library_version).uniq).to eq([ "4.0.5" ])

    fn = chunks.find_by(chunk_kind: "c_function")
    expect(fn.symbol_metadata["implements"]).to include("String#gsub (instance)")
    expect(fn.annotation).to include("# c function: rb_str_gsub")
    expect(fn.prose_annotation).to include("call-seq")
  end

  it "imports the Ruby stdlib file as code chunks via Prism" do
    Rag::Import::Pipeline.new(source).import!

    set_chunk = Rag::Chunk.where(ecosystem: "ruby-lang").find_by(chunk_kind: "method")
    expect(set_chunk.symbol_metadata["method_name"]).to eq("add")
  end
end
