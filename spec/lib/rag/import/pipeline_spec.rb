require "rails_helper"

RSpec.describe Rag::Import::Pipeline do
  let(:repo_path) { Rails.root.join("spec/fixtures/files/mini_repo") }
  let(:github) do
    dbl = instance_double(Rag::Import::GithubSource,
                          ref: "v7.1.5", locator: "https://github.com/rails/rails", source_type: "github_repo",
                          library_version: "7.1.5", ecosystem: "gems", content_hash: "abc123",
                          ingestion_groups: [
                            { files: Dir[repo_path.join("lib/**/*.rb").to_s], doc_type: "ruby_source" },
                            { files: Dir[repo_path.join("guides/source/*.md").to_s], doc_type: "markdown_guide" }
                          ])
    allow(dbl).to receive(:library_version_for).and_return("7.1.5")
    allow(dbl).to receive(:relative_path) { |p| Pathname(p).relative_path_from(repo_path).to_s }
    dbl
  end

  before { allow(Rag::EmbedChunkJob).to receive(:perform_later) }

  it "creates a source, documents, and chunks, and enqueues embedding jobs" do
    run = described_class.new(github).import!

    expect(run).to be_completed
    expect(Rag::Source.count).to eq(1)
    expect(Rag::Chunk.where(content_type: "code").count).to be >= 2
    expect(Rag::Chunk.where(content_type: "text").count).to be >= 1
    expect(Rag::EmbedChunkJob).to have_received(:perform_later).at_least(:once)
    expect(run.stats["chunks_created"]).to be > 0
  end

  it "stamps chunks with the source library_version and ecosystem" do
    described_class.new(github).import!
    chunk = Rag::Chunk.first
    expect(chunk.library_version).to eq("7.1.5")
    expect(chunk.ecosystem).to eq("gems")
  end

  it "is idempotent: re-importing unchanged content skips documents" do
    described_class.new(github).import!
    count_after_first = Rag::Chunk.count
    run2 = described_class.new(github).import!
    expect(run2.stats["documents_skipped"]).to be > 0
    expect(Rag::Chunk.count).to eq(count_after_first)
  end

  it "continues past a file that errors and records documents_failed" do
    bad_path = repo_path.join("lib/widget.rb").to_s
    allow(File).to receive(:read).and_call_original
    allow(File).to receive(:read).with(bad_path, any_args).and_raise(Errno::EACCES, "denied")

    run = described_class.new(github).import!

    expect(run).to be_completed
    expect(run.stats["documents_failed"]).to be >= 1
    expect(Rag::Chunk.where(content_type: "text").count).to be >= 1
  end

  it "continues past a document whose embedding raises NotImplementedError instead of aborting" do
    allow(Rag::EmbedChunkJob).to receive(:perform_later)
      .and_raise(NotImplementedError, "Use a queueing backend to enqueue jobs in the future")

    run = described_class.new(github).import!

    expect(run).to be_completed
    expect(run.stats["documents_failed"]).to be >= 1
  end

  it "marks the run failed and re-raises on a pipeline-level error" do
    allow(github).to receive(:ingestion_groups).and_raise(StandardError, "boom")
    expect { described_class.new(github).import! }.to raise_error(StandardError, "boom")
    expect(Rag::ImportRun.last).to be_failed
  end

  it "chunks C source via CParser when a c_source group is present" do
    c_repo = Rails.root.join("spec/fixtures/files/mini_repo")
    src = instance_double(Rag::Import::RubyDistSource,
                          ref: "4.0.5", locator: "https://www.ruby-lang.org", source_type: "ruby_release",
                          library_version: "4.0.5", ecosystem: "ruby-lang", content_hash: "z1",
                          ingestion_groups: [ { files: Dir[c_repo.join("*.c").to_s], doc_type: "c_source" } ])
    allow(src).to receive(:library_version_for).and_return("4.0.5")
    allow(src).to receive(:relative_path) { |p| Pathname(p).relative_path_from(c_repo).to_s }

    described_class.new(src).import!

    fn = Rag::Chunk.find_by(chunk_kind: "c_function", ecosystem: "ruby-lang")
    expect(fn).to be_present
    expect(fn.symbol_metadata["implements"]).to include("Widget#size (instance)")
    expect(fn.annotation).to include("# c function: widget_size")
  end
end
