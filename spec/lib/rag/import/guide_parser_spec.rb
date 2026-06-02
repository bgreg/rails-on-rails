require "rails_helper"

RSpec.describe Rag::Import::GuideParser do
  let(:markdown) { Rails.root.join("spec/fixtures/files/sample_guide.md").read }
  subject(:sections) { described_class.new(markdown, guide_name: "active_record_querying").sections }

  it "creates one chunk per H2/H3 section with a heading path" do
    paths = sections.map { |s| s[:heading_path] }
    expect(paths).to contain_exactly(
      "Conditions",
      "Conditions > Hash Conditions",
      "Ordering"
    )
  end

  it "includes the section body text" do
    hash_section = sections.find { |s| s[:heading_path] == "Conditions > Hash Conditions" }
    expect(hash_section[:body]).to include("Pass a hash to where.")
  end

  it "tags every section with the guide name" do
    expect(sections).to all(include(guide_name: "active_record_querying"))
  end

  it "does not treat dashed lines inside fenced code blocks as headings" do
    markdown = Rails.root.join("spec/fixtures/files/guide_with_code.md").read
    sections = described_class.new(markdown, guide_name: "querying").sections
    paths = sections.map { |s| s[:heading_path] }
    expect(paths).to contain_exactly("Explain", "Ordering")
    explain = sections.find { |s| s[:heading_path] == "Explain" }
    expect(explain[:body]).to include("QUERY PLAN")
    expect(explain[:body]).to include("Nested Loop")
  end

  it "drops sections whose body is empty (an H2 immediately followed by an H3)" do
    markdown = <<~MD
      Title
      =====

      Parent
      ------

      ### Child

      Child body text.
    MD
    sections = described_class.new(markdown, guide_name: "g").sections
    paths = sections.map { |s| s[:heading_path] }
    expect(paths).to eq([ "Parent > Child" ])
    expect(sections.first[:body]).to eq("Child body text.")
  end
end
