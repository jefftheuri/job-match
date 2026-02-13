require "rails_helper"
require_relative "../support/firestore_mock"

RSpec.describe RolesRepository do
  let(:firestore) { FirestoreMock.new }
  let(:repo) { described_class.new(firestore: firestore) }

  before do
    repo.create(id: "r1", attributes: { title: "Backend Engineer", keywords: %w[ruby rails], active: true })
    repo.create(id: "r2", attributes: { title: "Frontend Engineer", keywords: %w[react js], active: false })
  end

  describe "#active" do
    it "returns only active roles" do
      results = repo.active
      expect(results.length).to eq(1)
      expect(results.first[:title]).to eq("Backend Engineer")
    end
  end
end
