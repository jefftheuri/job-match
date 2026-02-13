require "rails_helper"

RSpec.describe "Api::Companies", type: :request do
  let(:repo) { CompaniesRepository.new }

  describe "GET /api/companies" do
    it "returns all companies" do
      repo.create(id: "c1", attributes: { name: "Acme", connector_type: "lever", active: true })
      repo.create(id: "c2", attributes: { name: "Beta", connector_type: "greenhouse", active: true })

      get "/api/companies"

      expect(response).to have_http_status(:ok)
      data = JSON.parse(response.body)
      expect(data.length).to eq(2)
    end
  end

  describe "GET /api/companies/:id" do
    it "returns a company" do
      repo.create(id: "c1", attributes: { name: "Acme", connector_type: "lever", active: true })

      get "/api/companies/c1"

      expect(response).to have_http_status(:ok)
      data = JSON.parse(response.body)
      expect(data["name"]).to eq("Acme")
    end

    it "returns 404 for missing company" do
      get "/api/companies/nonexistent"
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "POST /api/companies" do
    it "creates a company" do
      post "/api/companies", params: {
        company: { name: "NewCo", connector_type: "lever", lever_id: "newco", active: true }
      }

      expect(response).to have_http_status(:created)
      data = JSON.parse(response.body)
      expect(data["name"]).to eq("NewCo")
      expect(data["id"]).to be_present
    end
  end

  describe "PATCH /api/companies/:id" do
    it "updates a company" do
      repo.create(id: "c1", attributes: { name: "OldName", connector_type: "lever", active: true })

      patch "/api/companies/c1", params: { company: { name: "NewName" } }

      expect(response).to have_http_status(:ok)
      data = JSON.parse(response.body)
      expect(data["name"]).to eq("NewName")
    end

    it "returns 404 for missing company" do
      patch "/api/companies/nonexistent", params: { company: { name: "X" } }
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "DELETE /api/companies/:id" do
    it "deletes a company" do
      repo.create(id: "c1", attributes: { name: "Acme", connector_type: "lever", active: true })

      delete "/api/companies/c1"
      expect(response).to have_http_status(:no_content)
    end

    it "returns 404 for missing company" do
      delete "/api/companies/nonexistent"
      expect(response).to have_http_status(:not_found)
    end
  end
end
