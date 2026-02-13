require "rails_helper"

RSpec.describe "Api::Matches", type: :request do
  let(:repo) { MatchesRepository.new }

  before do
    repo.create(id: "m1", attributes: { role_id: "r1", job_id: "j1", run_id: "run1", score: 85, notified: false })
    repo.create(id: "m2", attributes: { role_id: "r1", job_id: "j2", run_id: "run1", score: 70, notified: false })
    repo.create(id: "m3", attributes: { role_id: "r2", job_id: "j3", run_id: "run2", score: 60, notified: true })
  end

  describe "GET /api/matches" do
    it "returns all matches" do
      get "/api/matches"

      expect(response).to have_http_status(:ok)
      data = JSON.parse(response.body)
      expect(data.length).to eq(3)
    end

    it "filters by role_id" do
      get "/api/matches", params: { role_id: "r1" }

      expect(response).to have_http_status(:ok)
      data = JSON.parse(response.body)
      expect(data.length).to eq(2)
    end

    it "filters by run_id" do
      get "/api/matches", params: { run_id: "run2" }

      expect(response).to have_http_status(:ok)
      data = JSON.parse(response.body)
      expect(data.length).to eq(1)
    end
  end

  describe "GET /api/matches/:id" do
    it "returns a match" do
      get "/api/matches/m1"

      expect(response).to have_http_status(:ok)
      data = JSON.parse(response.body)
      expect(data["score"]).to eq(85)
    end

    it "returns 404 for missing match" do
      get "/api/matches/nonexistent"
      expect(response).to have_http_status(:not_found)
    end
  end
end
