require "rails_helper"

RSpec.describe "Api::Jobs", type: :request do
  let(:repo) { JobsRepository.new }

  describe "GET /api/jobs" do
    it "returns recent jobs" do
      repo.create(id: "j1", attributes: { title: "Ruby Dev", company_id: "c1", source: "lever" })
      repo.create(id: "j2", attributes: { title: "Go Dev", company_id: "c1", source: "lever" })

      get "/api/jobs"

      expect(response).to have_http_status(:ok)
      data = JSON.parse(response.body)
      expect(data.length).to eq(2)
    end
  end

  describe "GET /api/jobs/:id" do
    it "returns a job" do
      repo.create(id: "j1", attributes: { title: "Ruby Dev", company_id: "c1", source: "lever" })

      get "/api/jobs/j1"

      expect(response).to have_http_status(:ok)
      data = JSON.parse(response.body)
      expect(data["title"]).to eq("Ruby Dev")
    end

    it "returns 404 for missing job" do
      get "/api/jobs/nonexistent"
      expect(response).to have_http_status(:not_found)
    end
  end
end
