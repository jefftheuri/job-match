require "rails_helper"

RSpec.describe "Dashboard::Companies", type: :request do
  let(:repo) { CompaniesRepository.new }

  describe "GET /dashboard/companies" do
    it "renders the companies index" do
      repo.create(id: "c1", attributes: { name: "Acme", connector_type: "lever", active: true })

      get "/dashboard/companies"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Acme")
    end
  end

  describe "GET /dashboard/companies/new" do
    it "renders the new company form" do
      get "/dashboard/companies/new"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Add Company")
    end
  end

  describe "POST /dashboard/companies" do
    it "creates a company and redirects" do
      post "/dashboard/companies", params: {
        company: { name: "NewCo", connector_type: "lever", lever_id: "newco", active: "true" }
      }

      expect(response).to have_http_status(:redirect)
      follow_redirect!
      expect(response.body).to include("NewCo")
    end
  end

  describe "GET /dashboard/companies/:id" do
    it "shows company details" do
      repo.create(id: "c1", attributes: { name: "Acme", connector_type: "lever", active: true })

      get "/dashboard/companies/c1"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Acme")
    end
  end

  describe "DELETE /dashboard/companies/:id" do
    it "deletes a company and redirects" do
      repo.create(id: "c1", attributes: { name: "Acme", connector_type: "lever", active: true })

      delete "/dashboard/companies/c1"

      expect(response).to have_http_status(:redirect)
    end
  end
end
