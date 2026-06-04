require "rails_helper"
require "rubygems/package"
require "zlib"
require "stringio"

RSpec.describe Rag::Import::TarballExtractor do
  def build_tarball(root)
    tar_io = StringIO.new
    Gem::Package::TarWriter.new(tar_io) do |tar|
      tar.add_file("#{root}/a.txt", 0o644) { |f| f.write("alpha") }
      tar.mkdir("#{root}/sub", 0o755)
      tar.add_file("#{root}/sub/b.txt", 0o644) { |f| f.write("beta") }
    end
    gz_io = StringIO.new
    Zlib::GzipWriter.wrap(gz_io) { |gz| gz.write(tar_io.string) }
    gz_io.string
  end

  it "extracts a gzipped tar into a temp dir with the root component stripped" do
    allow(URI).to receive(:open).and_return(StringIO.new(build_tarball("ruby-4.0.5")))

    dir = described_class.extract("https://example.com/ruby.tar.gz")

    expect(File.read(File.join(dir, "a.txt"))).to eq("alpha")
    expect(File.read(File.join(dir, "sub", "b.txt"))).to eq("beta")
  end

  it "raises on a sha256 mismatch" do
    data = build_tarball("ruby-4.0.5")
    allow(URI).to receive(:open).and_return(StringIO.new(data))

    expect { described_class.extract("https://example.com/ruby.tar.gz", sha256: "wrong") }
      .to raise_error(/sha256 mismatch/)
  end
end
