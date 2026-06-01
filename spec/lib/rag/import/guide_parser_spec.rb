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
end
