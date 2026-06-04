require "rails_helper"

RSpec.describe Rag::Import::CIndex do
  let(:source) do
    <<~C
      void Init_String(void) {
          rb_cString = rb_define_class("String", rb_cObject);
          rb_mComparable = rb_define_module("Comparable");
      }
    C
  end

  it "maps C globals to their Ruby constant names" do
    index = described_class.new
    index.scan(source)
    expect(index.constant_for("rb_cString")).to eq("String")
    expect(index.constant_for("rb_mComparable")).to eq("Comparable")
  end

  it "falls back to the variable name when unknown" do
    expect(described_class.new.constant_for("rb_cUnknown")).to eq("rb_cUnknown")
  end
end
