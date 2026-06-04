require "rails_helper"

RSpec.describe Rag::Import::Version do
  describe ".normalize" do
    it "zero-fills a two-place version to three places" do
      expect(described_class.normalize("8.0")).to eq("8.0.0")
    end

    it "keeps a three-place version unchanged" do
      expect(described_class.normalize("4.0.5")).to eq("4.0.5")
    end

    it "strips a leading v" do
      expect(described_class.normalize("v7.1.5")).to eq("7.1.5")
    end

    it "zero-fills a single segment" do
      expect(described_class.normalize("8")).to eq("8.0.0")
    end

    it "extracts digits from a branch-style name" do
      expect(described_class.normalize("ruby2.7")).to eq("2.7.0")
    end

    it "handles underscore tag format" do
      expect(described_class.normalize("v3_4_9")).to eq("3.4.9")
    end

    it "returns nil when there are no digits" do
      expect(described_class.normalize("master")).to be_nil
    end
  end
end
