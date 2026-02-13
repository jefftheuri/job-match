require "rails_helper"
require_relative "../support/firestore_mock"

class TestRepository < BaseRepository
  COLLECTION = "test_items".freeze
end

RSpec.describe BaseRepository do
  let(:firestore) { FirestoreMock.new }
  let(:repo) { TestRepository.new(firestore: firestore) }

  describe "#collection_name" do
    it "returns the COLLECTION constant" do
      expect(repo.collection_name).to eq("test_items")
    end
  end

  describe "#create" do
    it "creates a document with auto-generated id" do
      result = repo.create(attributes: { name: "Test Item" })

      expect(result[:id]).to be_present
      expect(result[:name]).to eq("Test Item")
      expect(result[:created_at]).to be_present
      expect(result[:updated_at]).to be_present
    end

    it "creates a document with a specific id" do
      result = repo.create(id: "custom_id", attributes: { name: "Custom" })

      expect(result[:id]).to eq("custom_id")
      expect(result[:name]).to eq("Custom")
    end
  end

  describe "#find" do
    it "returns a document by id" do
      repo.create(id: "item_1", attributes: { name: "Found Me" })
      result = repo.find("item_1")

      expect(result[:name]).to eq("Found Me")
    end

    it "returns nil for missing documents" do
      expect(repo.find("nonexistent")).to be_nil
    end
  end

  describe "#all" do
    it "returns all documents" do
      repo.create(id: "a", attributes: { name: "A" })
      repo.create(id: "b", attributes: { name: "B" })

      results = repo.all
      expect(results.length).to eq(2)
    end
  end

  describe "#update" do
    it "updates an existing document" do
      repo.create(id: "item_1", attributes: { name: "Old" })
      result = repo.update("item_1", attributes: { name: "New" })

      expect(result[:name]).to eq("New")
    end

    it "returns nil when document does not exist" do
      expect(repo.update("nonexistent", attributes: { name: "X" })).to be_nil
    end
  end

  describe "#delete" do
    it "deletes an existing document" do
      repo.create(id: "item_1", attributes: { name: "Delete Me" })
      expect(repo.delete("item_1")).to be true
      expect(repo.find("item_1")).to be_nil
    end

    it "returns false when document does not exist" do
      expect(repo.delete("nonexistent")).to be false
    end
  end

  describe "#where" do
    it "filters documents by field" do
      repo.create(id: "a", attributes: { status: "active", name: "A" })
      repo.create(id: "b", attributes: { status: "inactive", name: "B" })
      repo.create(id: "c", attributes: { status: "active", name: "C" })

      results = repo.where(:status, :==, "active")
      expect(results.length).to eq(2)
      expect(results.map { |r| r[:name] }).to contain_exactly("A", "C")
    end
  end
end
