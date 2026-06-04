require "rails_helper"
require Rails.root.join("mcp/formatter")

RSpec.describe RagMcp::Formatter do
  it "renders each result with its citation, version, and body" do
    result = {
      count: 2,
      results: [
        { citation: "rails/rails@v8.1.3 a.rb:1-3", library_version: "8.1", ecosystem: "gems", content_type: "code", body: "def a; end" },
        { citation: "rails/rails@v8.1.3 guides/source/g.md > Section", library_version: "8.1", ecosystem: "gems", content_type: "text", body: "prose" }
      ]
    }

    text = described_class.render("presence", result)

    expect(text).to include("rails/rails@v8.1.3 a.rb:1-3")
    expect(text).to include("def a; end")
    expect(text).to include("rails/rails@v8.1.3 guides/source/g.md > Section")
    expect(text).to include("gems 8.1")
  end

  it "reports clearly when there are no matches" do
    text = described_class.render("nonexistent thing", { count: 0, results: [] })
    expect(text).to match(/no match/i)
    expect(text).to include("nonexistent thing")
  end

  it "truncates very long bodies and marks the truncation" do
    long = "x" * (described_class::MAX_BODY + 500)
    result = { count: 1, results: [ { citation: "c", library_version: "8.1", ecosystem: "gems", content_type: "code", body: long } ] }

    text = described_class.render("q", result)

    expect(text.length).to be < long.length + 500
    expect(text).to match(/truncat/i)
  end
end
