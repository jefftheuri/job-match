require "rails_helper"

RSpec.describe Connectors::LinkedinConnector do
  let(:connector) { described_class.new }
  let(:company) do
    { id: "c3", name: "Gamma LLC", linkedin_search_terms: "Gamma software engineer", linkedin_location: "United States" }
  end

  describe "#fetch_jobs" do
    let(:linkedin_response) do
      [
        {
          "job_title" => "Software Engineer",
          "job_description" => "Build distributed systems.",
          "job_location" => "Austin, TX",
          "job_url" => "https://linkedin.com/jobs/view/111",
          "posted_date" => "2024-01-10"
        },
        {
          "job_title" => "DevOps Engineer",
          "job_description" => "Manage CI/CD pipelines.",
          "job_location" => "Remote",
          "job_url" => "https://linkedin.com/jobs/view/222",
          "posted_date" => "2024-01-12"
        }
      ]
    end

    before do
      allow(ENV).to receive(:fetch).and_call_original
      allow(ENV).to receive(:fetch).with("RAPIDAPI_KEY").and_return("test-api-key")
    end

    it "fetches and normalizes jobs from LinkedIn via RapidAPI" do
      stub_request(:post, "https://linkedin-jobs-search.p.rapidapi.com")
        .with(
          headers: { "X-RapidAPI-Key" => "test-api-key" }
        )
        .to_return(status: 200, body: linkedin_response.to_json, headers: { "Content-Type" => "application/json" })

      jobs = connector.fetch_jobs(company)

      expect(jobs.length).to eq(2)

      job = jobs.first
      expect(job[:external_id]).to eq("https://linkedin.com/jobs/view/111")
      expect(job[:title]).to eq("Software Engineer")
      expect(job[:location]).to eq("Austin, TX")
      expect(job[:source]).to eq("linkedin")
      expect(job[:company_id]).to eq("c3")
    end

    it "raises ConnectorError when RAPIDAPI_KEY is not set" do
      allow(ENV).to receive(:fetch).with("RAPIDAPI_KEY").and_call_original
      # Unset the key so fetch raises
      connector_without_key = described_class.new
      allow(ENV).to receive(:fetch).with("RAPIDAPI_KEY") { raise Connectors::BaseConnector::ConnectorError, "RAPIDAPI_KEY not set" }

      expect { connector_without_key.fetch_jobs(company) }
        .to raise_error(Connectors::BaseConnector::ConnectorError, /RAPIDAPI_KEY/)
    end

    it "raises ConnectorError on non-200 response" do
      stub_request(:post, "https://linkedin-jobs-search.p.rapidapi.com")
        .to_return(status: 429, body: "Rate limit exceeded")

      expect { connector.fetch_jobs(company) }
        .to raise_error(Connectors::BaseConnector::ConnectorError, /429/)
    end
  end
end
