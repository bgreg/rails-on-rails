require "rails_helper"

RSpec.describe Rag::Import::GithubDocsSource do
  let(:fixture) { Rails.root.join("spec/fixtures/files/mini_docs").to_s }

  def source(**opts)
    described_class.new(repo: "rubyreferences/rubychanges", ref: "master",
                        source_type: "ruby_changes", locator: "https://x", doc_type: "ruby_changes",
                        content_globs: [ "*.md", "*/*.md" ], **opts).tap do |s|
      allow(s).to receive(:extract_dir).and_return(fixture)
    end
  end

  it "reports ruby-lang provenance and the ref" do
    s = source
    expect(s.ecosystem).to eq("ruby-lang")
    expect(s.ref).to eq("master")
    expect(s.source_type).to eq("ruby_changes")
  end

  it "selects markdown by glob and excludes underscore dirs" do
    names = source.md_files.map { |f| source.relative_path(f) }
    expect(names).to include("3.4.md", "evolution.md")
    expect(names).not_to include("_src/ignore.md")
  end

  it "derives per-file library_version when version_by_filename" do
    s = source(version_by_filename: true)
    expect(s.library_version_for("3.4.md")).to eq("3.4.0")
    expect(s.library_version_for("evolution.md")).to be_nil
  end

  it "uses a fixed version when given one" do
    s = source(version: "2.7.0", version_by_filename: false)
    expect(s.library_version).to eq("2.7.0")
    expect(s.library_version_for("anything.md")).to eq("2.7.0")
  end

  it "exposes one ingestion group" do
    expect(source.ingestion_groups).to eq([ { files: source.md_files, doc_type: "ruby_changes" } ])
  end
end
