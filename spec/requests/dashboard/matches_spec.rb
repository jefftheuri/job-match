require "rails_helper"

RSpec.describe "Dashboard::Matches", type: :request do
  let(:matches_repo) { MatchesRepository.new }
  let(:roles_repo) { RolesRepository.new }

  describe "GET /dashboard/matches" do
    it "renders the matches index" do
      roles_repo.create(id: "r1", attributes: { title: "Backend Dev", keywords: [], active: true })
      matches_repo.create(id: "m1", attributes: { role_id: "r1", job_id: "j1", score: 85, notified: false })

      get "/dashboard/matches"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Matches")
    end
  end

  describe "GET /dashboard/matches/:id" do
    it "shows match details" do
      matches_repo.create(id: "m1", attributes: { role_id: "r1", job_id: "j1", score: 85, notified: false })

      get "/dashboard/matches/m1"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Match Details")
    end
  end
end
