require "rails_helper"

RSpec.describe StaticFindingAid::S3Cache do
  describe "#cache_is_valid?" do
    subject(:cache) { Class.new { include StaticFindingAid::S3Cache }.new }

    let(:document) do
      SolrDocument.new(
        "id"                       => "ark:/12345/example",
        "_version_"                => "12345",
        "total_component_count_is" => "42",
        "timestamp"                => "2026-02-20T00:00:00Z"
      )
    end

    let(:matching_metadata) do
      {
        "version"               => "12345",
        "total-component-count" => "42",
        "timestamp"             => "2026-02-20T00:00:00Z"
      }
    end

    it "returns true when all metadata fields match the document" do
      expect(cache.cache_is_valid?(matching_metadata, document)).to be true
    end

    it "returns false when version does not match" do
      expect(cache.cache_is_valid?(matching_metadata.merge("version" => "99999", "total-component-count" => "24"), document)).to be false
    end

    it "accepts a newer cache timestamp with a matching component count even when the version differs" do
      metadata = matching_metadata.merge("version" => "99999", "timestamp" => "2026-02-21T00:00:00Z")

      expect(cache.cache_is_valid?(metadata, document)).to be true
    end

    it "accepts an equal cache timestamp with a matching component count even when the version differs" do
      metadata = matching_metadata.merge("version" => "99999")

      expect(cache.cache_is_valid?(metadata, document)).to be true
    end

    it "returns false when component count does not match" do
      expect(cache.cache_is_valid?(matching_metadata.merge("total-component-count" => "0"), document)).to be false
    end

    it "returns false when timestamp is earlier than the document" do
      expect(cache.cache_is_valid?(matching_metadata.merge("timestamp" => "1999-01-01T00:00:00Z"), document)).to be false
    end

    it "returns false when the timestamp is newer but the component count differs" do
      metadata = matching_metadata.merge("total-component-count" => "43", "timestamp" => "2026-02-21T00:00:00Z")

      expect(cache.cache_is_valid?(metadata, document)).to be false
    end

    it "returns false when the timestamp is invalid" do
      expect(cache.cache_is_valid?(matching_metadata.merge("timestamp" => "not-a-timestamp"), document)).to be false
    end

    it "returns false when the document timestamp is invalid" do
      invalid_document = SolrDocument.new(document.to_h.merge("timestamp" => "not-a-timestamp"))

      expect(cache.cache_is_valid?(matching_metadata, invalid_document)).to be false
    end

    it "returns false when metadata is empty or a field is missing" do
      expect(cache.cache_is_valid?({}, document)).to be false
      %w[version total-component-count timestamp].each do |key|
        expect(cache.cache_is_valid?(matching_metadata.except(key), document)).to be false
      end
    end
  end
end
