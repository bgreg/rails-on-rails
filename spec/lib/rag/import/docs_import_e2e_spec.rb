require "rails_helper"

RSpec.describe "Reference docs import (E2E)", type: :model do
  before { allow(Rag::EmbedChunkJob).to receive(:perform_later) }

  def changes_source
    Rag::Import::GithubDocsSource.new(
      repo: "rubyreferences/rubychanges", ref: "master", source_type: "ruby_changes",
      locator: "https://x", doc_type: "ruby_changes", content_globs: [ "*.md" ], version_by_filename: true
    ).tap { |s| allow(s).to receive(:extract_dir).and_return(Rails.root.join("spec/fixtures/files/mini_docs").to_s) }
  end

  it "imports rubychanges as text chunks with per-file library_version and ruby-lang ecosystem" do
    run = Rag::Import::Pipeline.new(changes_source).import!
    expect(run).to be_completed

    chunks = Rag::Chunk.where(ecosystem: "ruby-lang", content_type: "text")
    versioned = chunks.joins(:document).where(rag_documents: { path: "3.4.md" }).first
    cross = chunks.joins(:document).where(rag_documents: { path: "evolution.md" }).first

    expect(versioned.library_version).to eq("3.4.0")
    expect(cross.library_version).to be_nil
  end
end
