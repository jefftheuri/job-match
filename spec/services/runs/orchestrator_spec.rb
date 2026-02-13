require "rails_helper"
require_relative "../../support/firestore_mock"

RSpec.describe Runs::Orchestrator do
  let(:firestore) { FirestoreMock.new }
  let(:companies_repo) { CompaniesRepository.new(firestore: firestore) }
  let(:jobs_repo) { JobsRepository.new(firestore: firestore) }
  let(:roles_repo) { RolesRepository.new(firestore: firestore) }
  let(:matches_repo) { MatchesRepository.new(firestore: firestore) }
  let(:runs_repo) { RunsRepository.new(firestore: firestore) }
  let(:scorer) { Matching::Scorer.new }

  let(:connector) { instance_double(Connectors::LeverConnector) }

  let(:orchestrator) do
    described_class.new(
      companies_repo: companies_repo,
      jobs_repo: jobs_repo,
      roles_repo: roles_repo,
      matches_repo: matches_repo,
      runs_repo: runs_repo,
      scorer: scorer
    )
  end

  before do
    # Seed active company and role
    companies_repo.create(id: "c1", attributes: {
      name: "Acme Corp", connector_type: "lever", lever_id: "acme", active: true
    })

    roles_repo.create(id: "r1", attributes: {
      title: "Ruby Engineer", keywords: %w[ruby rails api], active: true
    })

    # Stub connector creation
    allow(Connectors::LeverConnector).to receive(:new).and_return(connector)
  end

  describe "#execute" do
    context "when connector returns matching jobs" do
      before do
        allow(connector).to receive(:fetch_jobs).and_return([
          {
            external_id: "ext_1",
            title: "Senior Ruby Engineer",
            description: "Build Rails API services with Ruby.",
            location: "Remote",
            company_id: "c1",
            source: "lever"
          },
          {
            external_id: "ext_2",
            title: "Marketing Manager",
            description: "Lead marketing campaigns.",
            location: "NYC",
            company_id: "c1",
            source: "lever"
          }
        ])
      end

      it "fetches jobs, scores them, and stores matches" do
        result = orchestrator.execute

        expect(result[:run_id]).to be_present
        expect(result[:stats][:companies_processed]).to eq(1)
        expect(result[:stats][:jobs_fetched]).to eq(2)
        expect(result[:stats][:jobs_new]).to eq(2)
        expect(result[:stats][:matches_found]).to eq(1) # Only the Ruby job matches
      end

      it "creates a completed run record" do
        result = orchestrator.execute
        run = runs_repo.find(result[:run_id])

        expect(run[:status]).to eq("completed")
        expect(run[:completed_at]).to be_present
      end

      it "stores matches with correct attributes" do
        orchestrator.execute
        matches = matches_repo.all

        expect(matches.length).to eq(1)
        match = matches.first
        expect(match[:role_id]).to eq("r1")
        expect(match[:score]).to be > 0
        expect(match[:notified]).to be false
      end
    end

    context "when connector returns no jobs" do
      before do
        allow(connector).to receive(:fetch_jobs).and_return([])
      end

      it "completes with zero stats" do
        result = orchestrator.execute

        expect(result[:stats][:jobs_fetched]).to eq(0)
        expect(result[:stats][:matches_found]).to eq(0)
      end
    end

    context "when connector raises an error" do
      before do
        allow(connector).to receive(:fetch_jobs)
          .and_raise(Connectors::BaseConnector::ConnectorError, "API down")
      end

      it "skips the company and still completes the run" do
        result = orchestrator.execute

        expect(result[:stats][:companies_processed]).to eq(1)
        expect(result[:stats][:jobs_fetched]).to eq(0)

        run = runs_repo.find(result[:run_id])
        expect(run[:status]).to eq("completed")
      end
    end

    context "when job already exists (upsert)" do
      before do
        # Pre-existing job
        jobs_repo.create(id: "existing_job", attributes: {
          external_id: "ext_1", title: "Old Title", company_id: "c1", source: "lever"
        })

        allow(connector).to receive(:fetch_jobs).and_return([
          {
            external_id: "ext_1",
            title: "Senior Ruby Engineer",
            description: "Updated description with ruby and rails.",
            location: "Remote",
            company_id: "c1",
            source: "lever"
          }
        ])
      end

      it "updates the existing job instead of creating a duplicate" do
        result = orchestrator.execute

        expect(result[:stats][:jobs_new]).to eq(0)
        all_jobs = jobs_repo.all
        expect(all_jobs.length).to eq(1)
      end
    end
  end
end
