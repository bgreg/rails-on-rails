require "rails_helper"

RSpec.describe Rag::Import::RubyVersions do
  let(:releases) do
    YAML.safe_load(<<~YAML)
      - version: 4.0.5
        url:
          gz: https://cache.ruby-lang.org/pub/ruby/4.0/ruby-4.0.5.tar.gz
        sha256:
          gz: aaa
      - version: 4.0.0-preview3
        url:
          gz: https://cache.ruby-lang.org/pub/ruby/4.0/ruby-4.0.0-preview3.tar.gz
        sha256:
          gz: bbb
      - version: 3.4.9
        url:
          gz: https://cache.ruby-lang.org/pub/ruby/3.4/ruby-3.4.9.tar.gz
        sha256:
          gz: ccc
    YAML
  end

  before { allow(described_class).to receive(:fetch_yaml).and_return(releases) }

  it "selects the highest stable release, ignoring previews" do
    latest = described_class.latest_stable
    expect(latest.version).to eq("4.0.5")
    expect(latest.url).to eq("https://cache.ruby-lang.org/pub/ruby/4.0/ruby-4.0.5.tar.gz")
    expect(latest.sha256).to eq("aaa")
  end
end
