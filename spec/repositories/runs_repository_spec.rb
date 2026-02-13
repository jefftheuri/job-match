require "rails_helper"
require_relative "../support/firestore_mock"

RSpec.describe RunsRepository do
  let(:firestore) { FirestoreMock.new }
  let(:repo) { described_class.new(firestore: firestore) }

  describe "#mark_completed" do
    it "marks a run as completed with stats" do
      repo.create(id: "run1", attributes: { status: "running" })
      result = repo.mark_completed("run1", stats: { jobs_fetched: 10, matches_found: 3 })

      expect(result[:status]).to eq("completed")
      expect(result[:completed_at]).to be_present
      expect(result[:stats][:jobs_fetched]).to eq(10)
    end
  end

  describe "#mark_failed" do
    it "marks a run as failed with error message" do
      repo.create(id: "run1", attributes: { status: "running" })
      result = repo.mark_failed("run1", error: "Connection timeout")

      expect(result[:status]).to eq("failed")
      expect(result[:error]).to eq("Connection timeout")
    end
  end

  describe "#latest" do
    it "returns the most recent run" do
      repo.create(id: "run1", attributes: { status: "completed", created_at: "2024-01-01T00:00:00Z" })
      repo.create(id: "run2", attributes: { status: "running", created_at: "2024-01-02T00:00:00Z" })

      result = repo.latest
      expect(result[:id]).to eq("run2")
    end

    it "returns nil when no runs exist" do
      expect(repo.latest).to be_nil
    end
  end
end
