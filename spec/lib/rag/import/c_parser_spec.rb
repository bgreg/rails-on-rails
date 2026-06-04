require "rails_helper"

RSpec.describe Rag::Import::CParser do
  let(:source) do
    <<~C
      /*
       *  call-seq:
       *     str.gsub(pattern, replacement)   -> new_str
       */
      static VALUE
      rb_str_gsub(int argc, VALUE *argv, VALUE str)
      {
          return str_gsub(argc, argv, str, 0);
      }

      void
      Init_String(void)
      {
          rb_cString = rb_define_class("String", rb_cObject);
          rb_define_method(rb_cString, "gsub", rb_str_gsub, -1);
      }
    C
  end

  let(:index) { Rag::Import::CIndex.new.tap { |i| i.scan(source) } }

  subject(:chunks) { described_class.new(source, file: "string.c", index: index).chunks }

  it "chunks each C function with name and line range" do
    fn = chunks.find { |c| c[:symbol_metadata][:function_name] == "rb_str_gsub" }
    expect(fn[:chunk_kind]).to eq("c_function")
    expect(fn[:symbol_metadata][:static]).to be(true)
    expect(fn[:body]).to include("str_gsub(argc, argv, str, 0)")
    expect(fn[:start_line]).to be < fn[:end_line]
  end

  it "attaches the Ruby method binding resolved through the index" do
    fn = chunks.find { |c| c[:symbol_metadata][:function_name] == "rb_str_gsub" }
    expect(fn[:symbol_metadata][:implements]).to include("String#gsub (instance)")
  end

  it "captures the preceding call-seq comment as prose" do
    fn = chunks.find { |c| c[:symbol_metadata][:function_name] == "rb_str_gsub" }
    expect(fn[:prose_annotation]).to include("call-seq")
    expect(fn[:prose_source]).to eq("rdoc")
  end
end
