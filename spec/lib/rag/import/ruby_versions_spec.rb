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
      - version: 3.3.11
        url:
          gz: https://cache.ruby-lang.org/pub/ruby/3.3/ruby-3.3.11.tar.gz
        sha256:
          gz: ddd
    YAML
  end

  it "selects the highest stable release, ignoring previews" do
    allow(described_class).to receive(:fetch_yaml).and_return(releases)

    latest = described_class.latest_stable
    expect(latest.version).to eq("4.0.5")
    expect(latest.url).to eq("https://cache.ruby-lang.org/pub/ruby/4.0/ruby-4.0.5.tar.gz")
    expect(latest.sha256).to eq("aaa")
  end

  describe ".find" do
    before { allow(described_class).to receive(:fetch_yaml).and_return(releases) }

    it "resolves an exact stable version to its release" do
      release = described_class.find("3.3.11")
      expect(release.version).to eq("3.3.11")
      expect(release.url).to eq("https://cache.ruby-lang.org/pub/ruby/3.3/ruby-3.3.11.tar.gz")
      expect(release.sha256).to eq("ddd")
    end

    it "raises when the version is not present" do
      expect { described_class.find("3.3.99") }
        .to raise_error(/3\.3\.99 not found/)
    end

    it "does not resolve preview versions" do
      expect { described_class.find("4.0.0-preview3") }
        .to raise_error(/not found/)
    end
  end

  describe ".latest_in_major" do
    before { allow(described_class).to receive(:fetch_yaml).and_return(releases) }

    it "selects the highest stable release within the major series" do
      release = described_class.latest_in_major(3)
      expect(release.version).to eq("3.4.9")
    end

    it "raises when no release exists for the major series" do
      expect { described_class.latest_in_major(2) }
        .to raise_error(/No stable Ruby 2\.x/)
    end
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
