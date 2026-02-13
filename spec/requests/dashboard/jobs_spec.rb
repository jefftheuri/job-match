require "rails_helper"

RSpec.describe "Dashboard::Jobs", type: :request do
  let(:repo) { JobsRepository.new }

  describe "GET /dashboard/jobs" do
    it "renders the jobs index" do
      repo.create(id: "j1", attributes: { title: "Rails Developer", company_name: "Acme", source: "lever", location: "Remote" })

      get "/dashboard/jobs"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Rails Developer")
    end

    it "filters by search query" do
      repo.create(id: "j1", attributes: { title: "Rails Developer", company_name: "Acme", source: "lever" })
      repo.create(id: "j2", attributes: { title: "Go Engineer", company_name: "Beta", source: "lever" })

      get "/dashboard/jobs", params: { q: "rails" }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Rails Developer")
      expect(response.body).not_to include("Go Engineer")
    end
  end

  describe "GET /dashboard/jobs/:id" do
    it "shows job details" do
      repo.create(id: "j1", attributes: { title: "Rails Developer", company_name: "Acme", source: "lever", description: "A great role" })

      get "/dashboard/jobs/j1"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Rails Developer")
      expect(response.body).to include("A great role")
    end
  end
end
