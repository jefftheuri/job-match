require "rails_helper"

RSpec.describe "Dashboard::Roles", type: :request do
  let(:repo) { RolesRepository.new }

  describe "GET /dashboard/roles" do
    it "renders the roles index" do
      repo.create(id: "r1", attributes: { title: "Backend Engineer", keywords: ["ruby", "rails"], active: true })

      get "/dashboard/roles"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Backend Engineer")
    end
  end

  describe "GET /dashboard/roles/new" do
    it "renders the new role form" do
      get "/dashboard/roles/new"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Add Role")
    end
  end

  describe "POST /dashboard/roles" do
    it "creates a role and redirects" do
      post "/dashboard/roles", params: {
        role: { title: "Frontend Dev", keywords_string: "react, vue", active: "true", notification_email: "test@example.com" }
      }

      expect(response).to have_http_status(:redirect)
      follow_redirect!
      expect(response.body).to include("Frontend Dev")
    end
  end

  describe "GET /dashboard/roles/:id" do
    it "shows role details" do
      repo.create(id: "r1", attributes: { title: "Backend Engineer", keywords: ["ruby"], active: true })

      get "/dashboard/roles/r1"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Backend Engineer")
    end
  end

  describe "DELETE /dashboard/roles/:id" do
    it "deletes a role and redirects" do
      repo.create(id: "r1", attributes: { title: "Backend Engineer", keywords: [], active: true })

      delete "/dashboard/roles/r1"

      expect(response).to have_http_status(:redirect)
    end
  end
end
