require "rails_helper"

RSpec.describe Rag::Import::Annotator do
  it "annotates a method with owner, kind, and params" do
    chunk = { chunk_kind: "method", symbol_metadata: { method_name: "has_many", nesting: "ActiveRecord::Associations",
                                                       singleton: false, visibility: "public",
                                                       params: "name, scope = nil, **options" } }
    annotation = described_class.call(chunk)
    expect(annotation).to include("# method: has_many")
    expect(annotation).to include("# owner: ActiveRecord::Associations")
    expect(annotation).to include("# kind: instance method (public)")
    expect(annotation).to include("# params: name, scope = nil, **options")
  end

  it "annotates a class with superclass, mixins, macros, and metaprogramming" do
    chunk = { chunk_kind: "class_body", symbol_metadata: { nesting: "Account", superclass: "ApplicationRecord",
                                                           includes: [ "Comparable" ], extends: [ "Searchable" ],
                                                           prepends: [], macros: [ "attr_accessor", "delegate" ],
                                                           metaprogramming: [ "define_method", "method_missing" ] } }
    annotation = described_class.call(chunk)
    expect(annotation).to include("# class: Account < ApplicationRecord")
    expect(annotation).to include("# includes: Comparable")
    expect(annotation).to include("# extends: Searchable")
    expect(annotation).to include("# macros: attr_accessor, delegate")
    expect(annotation).to include("# metaprogramming: define_method, method_missing")
  end

  it "marks (none) for a method with no params" do
    chunk = { chunk_kind: "method", symbol_metadata: { method_name: "total", nesting: "Invoice",
                                                       singleton: false, visibility: "private", params: "" } }
    expect(described_class.call(chunk)).to include("# params: (none)")
  end

  it "annotates a c_function with its name, file, and bindings" do
    chunk = { chunk_kind: "c_function", symbol_metadata: { function_name: "rb_str_gsub", file: "string.c",
                                                           implements: [ "String#gsub (instance)" ] } }
    out = described_class.call(chunk)
    expect(out).to include("# c function: rb_str_gsub")
    expect(out).to include("# file: string.c")
    expect(out).to include("# implements: String#gsub (instance)")
  end

  it "omits the implements line when a c_function has no bindings" do
    chunk = { chunk_kind: "c_function", symbol_metadata: { function_name: "internal_helper", file: "string.c",
                                                           implements: [] } }
    out = described_class.call(chunk)
    expect(out).to include("# c function: internal_helper")
    expect(out).not_to include("# implements:")
  end
end
