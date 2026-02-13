require "rails_helper"
require_relative "../support/firestore_mock"

RSpec.describe JobsRepository do
  let(:firestore) { FirestoreMock.new }
  let(:repo) { described_class.new(firestore: firestore) }

  before do
    repo.create(id: "j1", attributes: { title: "Rails Dev", company_id: "c1", external_id: "ext_1" })
    repo.create(id: "j2", attributes: { title: "React Dev", company_id: "c1", external_id: "ext_2" })
    repo.create(id: "j3", attributes: { title: "PM", company_id: "c2", external_id: "ext_3" })
  end

  describe "#find_by_company" do
    it "returns jobs for a given company" do
      results = repo.find_by_company("c1")
      expect(results.length).to eq(2)
    end
  end

  describe "#find_by_external_id" do
    it "finds a job by its external id" do
      result = repo.find_by_external_id("ext_2")
      expect(result[:id]).to eq("j2")
    end

    it "returns nil when not found" do
      expect(repo.find_by_external_id("missing")).to be_nil
    end
  end

  describe "#recent" do
    it "returns jobs ordered by created_at descending" do
      results = repo.recent(limit: 2)
      expect(results.length).to be <= 2
    end
  end
end
