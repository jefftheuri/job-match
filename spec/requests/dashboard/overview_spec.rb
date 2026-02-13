require "rails_helper"

RSpec.describe "Dashboard::Overview", type: :request do
  describe "GET /dashboard" do
    it "renders the overview page" do
      get "/dashboard"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Dashboard Overview")
    end
  end

  describe "GET / (root)" do
    it "renders the dashboard overview" do
      get "/"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Dashboard Overview")
    end
  end
end
