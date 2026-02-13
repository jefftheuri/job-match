require "rails_helper"

RSpec.describe "Api::Webhooks", type: :request do
  describe "POST /api/webhooks/run" do
    it "triggers an orchestrator run and returns result" do
      mock_result = { run_id: "run_123", stats: { companies_processed: 2, jobs_fetched: 10, matches_found: 3 } }
      orchestrator = instance_double(Runs::Orchestrator, execute: mock_result)
      allow(Runs::Orchestrator).to receive(:new).and_return(orchestrator)

      post "/api/webhooks/run"

      expect(response).to have_http_status(:ok)
      data = JSON.parse(response.body)
      expect(data["status"]).to eq("completed")
      expect(data["run_id"]).to eq("run_123")
      expect(data["stats"]["matches_found"]).to eq(3)
    end

    it "returns 500 when orchestrator fails" do
      orchestrator = instance_double(Runs::Orchestrator)
      allow(orchestrator).to receive(:execute).and_raise(StandardError, "Something broke")
      allow(Runs::Orchestrator).to receive(:new).and_return(orchestrator)

      post "/api/webhooks/run"

      expect(response).to have_http_status(:internal_server_error)
      data = JSON.parse(response.body)
      expect(data["status"]).to eq("failed")
    end
  end
end
