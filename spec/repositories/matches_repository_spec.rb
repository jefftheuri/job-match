require "rails_helper"
require_relative "../support/firestore_mock"

RSpec.describe MatchesRepository do
  let(:firestore) { FirestoreMock.new }
  let(:repo) { described_class.new(firestore: firestore) }

  before do
    repo.create(id: "m1", attributes: { role_id: "r1", job_id: "j1", run_id: "run1", score: 90, notified: false })
    repo.create(id: "m2", attributes: { role_id: "r1", job_id: "j2", run_id: "run1", score: 75, notified: true })
    repo.create(id: "m3", attributes: { role_id: "r2", job_id: "j3", run_id: "run2", score: 60, notified: false })
  end

  describe "#find_by_role" do
    it "returns matches for a given role" do
      results = repo.find_by_role("r1")
      expect(results.length).to eq(2)
    end
  end

  describe "#find_by_job" do
    it "returns matches for a given job" do
      results = repo.find_by_job("j1")
      expect(results.length).to eq(1)
    end
  end

  describe "#find_by_run" do
    it "returns matches for a given run" do
      results = repo.find_by_run("run1")
      expect(results.length).to eq(2)
    end
  end

  describe "#unnotified" do
    it "returns only unnotified matches" do
      results = repo.unnotified
      expect(results.length).to eq(2)
      expect(results.map { |r| r[:notified] }).to all(be false)
    end
  end
end
