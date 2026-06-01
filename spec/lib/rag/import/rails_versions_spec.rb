require "rails_helper"

RSpec.describe Rag::Import::RailsVersions do
  it "returns the latest stable tag for each of Rails 6, 7, 8" do
    allow(described_class).to receive(:fetch).and_return([
      { "number" => "8.0.2", "prerelease" => false },
      { "number" => "8.1.0.beta1", "prerelease" => true },
      { "number" => "7.2.2", "prerelease" => false },
      { "number" => "7.1.5", "prerelease" => false },
      { "number" => "6.1.7.10", "prerelease" => false },
      { "number" => "6.0.6.1", "prerelease" => false },
      { "number" => "5.2.8.1", "prerelease" => false }
    ])
    expect(described_class.latest_stable).to eq([ "v6.1.7.10", "v7.2.2", "v8.0.2" ])
  end

  it "excludes prereleases" do
    allow(described_class).to receive(:fetch).and_return([
      { "number" => "8.1.0.rc1", "prerelease" => true },
      { "number" => "8.0.2", "prerelease" => false }
    ])
    expect(described_class.latest_stable(majors: [ 8 ])).to eq([ "v8.0.2" ])
  end
end
