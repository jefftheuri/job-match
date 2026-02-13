require "rails_helper"

RSpec.describe "Api::Roles", type: :request do
  let(:repo) { RolesRepository.new }

  describe "GET /api/roles" do
    it "returns all roles" do
      repo.create(id: "r1", attributes: { title: "Ruby Dev", keywords: %w[ruby rails], active: true })

      get "/api/roles"

      expect(response).to have_http_status(:ok)
      data = JSON.parse(response.body)
      expect(data.length).to eq(1)
    end
  end

  describe "GET /api/roles/:id" do
    it "returns a role" do
      repo.create(id: "r1", attributes: { title: "Ruby Dev", keywords: %w[ruby], active: true })

      get "/api/roles/r1"

      expect(response).to have_http_status(:ok)
      data = JSON.parse(response.body)
      expect(data["title"]).to eq("Ruby Dev")
    end

    it "returns 404 for missing role" do
      get "/api/roles/nonexistent"
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "POST /api/roles" do
    it "creates a role" do
      post "/api/roles", params: {
        role: { title: "Go Engineer", keywords: %w[go golang], active: true }
      }

      expect(response).to have_http_status(:created)
      data = JSON.parse(response.body)
      expect(data["title"]).to eq("Go Engineer")
      expect(data["keywords"]).to eq(%w[go golang])
    end
  end

  describe "PATCH /api/roles/:id" do
    it "updates a role" do
      repo.create(id: "r1", attributes: { title: "Old Title", keywords: [], active: true })

      patch "/api/roles/r1", params: { role: { title: "New Title" } }

      expect(response).to have_http_status(:ok)
      data = JSON.parse(response.body)
      expect(data["title"]).to eq("New Title")
    end
  end

  describe "DELETE /api/roles/:id" do
    it "deletes a role" do
      repo.create(id: "r1", attributes: { title: "Delete Me", keywords: [], active: true })

      delete "/api/roles/r1"
      expect(response).to have_http_status(:no_content)
    end
  end
end
