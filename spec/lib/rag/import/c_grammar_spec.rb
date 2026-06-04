require "rails_helper"

RSpec.describe Rag::Import::CGrammar do
  it "loads the compiled C grammar as a TreeSitter language" do
    expect(described_class.path).to exist
    expect(described_class.language).to be_a(TreeSitter::Language)
  end

  it "parses C source into a tree whose root is a translation_unit" do
    parser = TreeSitter::Parser.new
    parser.language = described_class.language
    tree = parser.parse_string(nil, "int main() { return 0; }")
    expect(tree.root_node.type).to eq(:translation_unit)
  end
end
