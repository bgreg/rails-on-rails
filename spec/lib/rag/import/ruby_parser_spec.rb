require "rails_helper"

RSpec.describe Rag::Import::RubyParser do
  let(:source) { Rails.root.join("spec/fixtures/files/sample_model.rb").read }
  subject(:chunks) { described_class.new(source).chunks }

  it "emits a chunk per method plus one class body and one module body" do
    kinds = chunks.map { |c| c[:chunk_kind] }
    expect(kinds).to contain_exactly("module_body", "class_body", "method", "method", "method")
  end

  it "captures the instance method with nesting, visibility, and line range" do
    total = chunks.find { |c| c[:symbol_metadata][:method_name] == "total" }
    expect(total[:symbol_metadata][:nesting]).to eq("Billing::Invoice")
    expect(total[:symbol_metadata][:singleton]).to eq(false)
    expect(total[:symbol_metadata][:visibility]).to eq("public")
    expect(total[:start_line]).to eq(5)
    expect(total[:end_line]).to eq(7)
  end

  it "marks self methods as singleton" do
    creator = chunks.find { |c| c[:symbol_metadata][:method_name] == "create_for" }
    expect(creator[:symbol_metadata][:singleton]).to eq(true)
  end

  it "tracks private visibility for methods after the private keyword" do
    tax = chunks.find { |c| c[:symbol_metadata][:method_name] == "tax" }
    expect(tax[:symbol_metadata][:visibility]).to eq("private")
  end

  it "captures the parameter signature of methods" do
    creator = chunks.find { |c| c[:symbol_metadata][:method_name] == "create_for" }
    total = chunks.find { |c| c[:symbol_metadata][:method_name] == "total" }
    expect(creator[:symbol_metadata][:params]).to eq("account")
    expect(total[:symbol_metadata][:params]).to eq("")
  end

  context "with a class using mixins and metaprogramming" do
    let(:source) { Rails.root.join("spec/fixtures/files/rich_model.rb").read }

    it "captures superclass, mixins, macros, and metaprogramming on the class body" do
      meta = chunks.find { |c| c[:chunk_kind] == "class_body" }[:symbol_metadata]
      expect(meta[:superclass]).to eq("ApplicationRecord")
      expect(meta[:includes]).to eq([ "Comparable" ])
      expect(meta[:extends]).to eq([ "Searchable" ])
      expect(meta[:macros]).to include("attr_accessor", "delegate")
      expect(meta[:metaprogramming]).to include("define_method", "method_missing")
    end
  end
end
