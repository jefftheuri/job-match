require "rails_helper"

RSpec.describe Connectors::GreenhouseConnector do
  let(:connector) { described_class.new }
  let(:company) { { id: "c2", name: "Beta Inc", greenhouse_id: "betainc" } }

  describe "#fetch_jobs" do
    let(:greenhouse_response) do
      {
        "jobs" => [
          {
            "id" => 12345,
            "title" => "Frontend Developer",
            "content" => "<p>Build amazing UIs.</p>",
            "location" => { "name" => "New York, NY" },
            "departments" => [{ "name" => "Engineering" }],
            "absolute_url" => "https://boards.greenhouse.io/betainc/jobs/12345",
            "updated_at" => "2024-01-15T10:00:00Z"
          },
          {
            "id" => 67890,
            "title" => "Data Scientist",
            "content" => "<p>Analyze data.</p>",
            "location" => { "name" => "Remote" },
            "departments" => [{ "name" => "Data" }, { "name" => "Analytics" }],
            "absolute_url" => "https://boards.greenhouse.io/betainc/jobs/67890",
            "updated_at" => "2024-01-20T10:00:00Z"
          }
        ]
      }
    end

    it "fetches and normalizes jobs from Greenhouse" do
      stub_request(:get, "https://boards-api.greenhouse.io/v1/boards/betainc/jobs?content=true")
        .to_return(status: 200, body: greenhouse_response.to_json, headers: { "Content-Type" => "application/json" })

      jobs = connector.fetch_jobs(company)

      expect(jobs.length).to eq(2)

      job = jobs.first
      expect(job[:external_id]).to eq("12345")
      expect(job[:title]).to eq("Frontend Developer")
      expect(job[:location]).to eq("New York, NY")
      expect(job[:department]).to eq("Engineering")
      expect(job[:source]).to eq("greenhouse")
      expect(job[:company_id]).to eq("c2")
    end

    it "handles multiple departments" do
      stub_request(:get, "https://boards-api.greenhouse.io/v1/boards/betainc/jobs?content=true")
        .to_return(status: 200, body: greenhouse_response.to_json, headers: { "Content-Type" => "application/json" })

      jobs = connector.fetch_jobs(company)
      expect(jobs.last[:department]).to eq("Data, Analytics")
    end

    it "raises ConnectorError on non-200 response" do
      stub_request(:get, "https://boards-api.greenhouse.io/v1/boards/betainc/jobs?content=true")
        .to_return(status: 500, body: "Internal Server Error")

      expect { connector.fetch_jobs(company) }
        .to raise_error(Connectors::BaseConnector::ConnectorError, /500/)
    end
  end
end
