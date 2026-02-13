require "rails_helper"

RSpec.describe "Dashboard::Runs", type: :request do
  let(:repo) { RunsRepository.new }

  describe "GET /dashboard/runs" do
    it "renders the runs index" do
      repo.create(id: "run1", attributes: { status: "completed", stats: { jobs_fetched: 10, matches_created: 3 } })

      get "/dashboard/runs"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Runs")
    end
  end

  describe "GET /dashboard/runs/:id" do
    it "shows run details" do
      repo.create(id: "run1", attributes: { status: "completed", stats: { jobs_fetched: 10 } })

      get "/dashboard/runs/run1"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Run Details")
    end
  end
end
