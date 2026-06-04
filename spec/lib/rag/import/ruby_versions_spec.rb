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

  it "selects the highest stable release, ignoring previews" do
    allow(described_class).to receive(:fetch_yaml).and_return(releases)

    latest = described_class.latest_stable
    expect(latest.version).to eq("4.0.5")
    expect(latest.url).to eq("https://cache.ruby-lang.org/pub/ruby/4.0/ruby-4.0.5.tar.gz")
    expect(latest.sha256).to eq("aaa")
  end

  it "parses real releases.yml that contains date fields without raising" do
    yaml_with_dates = <<~YAML
      - version: 4.0.5
        date: 2026-05-20
        url:
          gz: https://cache.ruby-lang.org/pub/ruby/4.0/ruby-4.0.5.tar.gz
        sha256:
          gz: aaa
    YAML
    allow(URI).to receive(:open) { StringIO.new(yaml_with_dates) }

    expect { described_class.latest_stable }.not_to raise_error
    expect(described_class.latest_stable.version).to eq("4.0.5")
  end
end
