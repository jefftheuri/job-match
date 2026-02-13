require "rails_helper"
require_relative "../support/firestore_mock"

RSpec.describe CompaniesRepository do
  let(:firestore) { FirestoreMock.new }
  let(:repo) { described_class.new(firestore: firestore) }

  before do
    repo.create(id: "c1", attributes: { name: "Acme Corp", connector_type: "lever", active: true })
    repo.create(id: "c2", attributes: { name: "Beta Inc", connector_type: "greenhouse", active: true })
    repo.create(id: "c3", attributes: { name: "Gamma LLC", connector_type: "lever", active: false })
  end

  describe "#find_by_name" do
    it "finds a company by exact name" do
      result = repo.find_by_name("Acme Corp")
      expect(result[:id]).to eq("c1")
    end

    it "returns nil when not found" do
      expect(repo.find_by_name("Unknown")).to be_nil
    end
  end

  describe "#find_by_connector" do
    it "returns companies with matching connector type" do
      results = repo.find_by_connector("lever")
      expect(results.length).to eq(2)
    end
  end

  describe "#active" do
    it "returns only active companies" do
      results = repo.active
      expect(results.length).to eq(2)
      expect(results.map { |r| r[:active] }).to all(be true)
    end
  end
end
