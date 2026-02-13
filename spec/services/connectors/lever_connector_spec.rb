require "rails_helper"

RSpec.describe Connectors::LeverConnector do
  let(:connector) { described_class.new }
  let(:company) { { id: "c1", name: "Acme", lever_id: "acme" } }

  describe "#fetch_jobs" do
    let(:lever_response) do
      [
        {
          "id" => "abc-123",
          "text" => "Senior Ruby Engineer",
          "descriptionPlain" => "Build great things with Ruby.",
          "categories" => {
            "location" => "San Francisco, CA",
            "department" => "Engineering",
            "team" => "Backend"
          },
          "hostedUrl" => "https://jobs.lever.co/acme/abc-123",
          "createdAt" => 1700000000000
        },
        {
          "id" => "def-456",
          "text" => "Product Manager",
          "descriptionPlain" => "Lead product strategy.",
          "categories" => {
            "location" => "Remote",
            "department" => "Product",
            "team" => nil
          },
          "hostedUrl" => "https://jobs.lever.co/acme/def-456",
          "createdAt" => 1700100000000
        }
      ]
    end

    it "fetches and normalizes jobs from Lever" do
      stub_request(:get, "https://api.lever.co/v0/postings/acme?mode=json")
        .to_return(status: 200, body: lever_response.to_json, headers: { "Content-Type" => "application/json" })

      jobs = connector.fetch_jobs(company)

      expect(jobs.length).to eq(2)

      job = jobs.first
      expect(job[:external_id]).to eq("abc-123")
      expect(job[:title]).to eq("Senior Ruby Engineer")
      expect(job[:location]).to eq("San Francisco, CA")
      expect(job[:department]).to eq("Engineering")
      expect(job[:source]).to eq("lever")
      expect(job[:company_id]).to eq("c1")
      expect(job[:url]).to include("lever.co")
    end

    it "raises ConnectorError on non-200 response" do
      stub_request(:get, "https://api.lever.co/v0/postings/acme?mode=json")
        .to_return(status: 404, body: "Not Found")

      expect { connector.fetch_jobs(company) }
        .to raise_error(Connectors::BaseConnector::ConnectorError, /404/)
    end

    it "raises ConnectorError on network failure" do
      stub_request(:get, "https://api.lever.co/v0/postings/acme?mode=json")
        .to_timeout

      expect { connector.fetch_jobs(company) }
        .to raise_error(Connectors::BaseConnector::ConnectorError, /Failed to fetch/)
    end
  end
end
