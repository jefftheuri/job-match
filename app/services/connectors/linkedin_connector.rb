module Connectors
  class LinkedinConnector < BaseConnector
    BASE_URL = "https://linkedin-jobs-search.p.rapidapi.com".freeze

    def fetch_jobs(company)
      api_key = ENV.fetch("RAPIDAPI_KEY") { raise ConnectorError, "RAPIDAPI_KEY not set" }

      safe_request do
        response = self.class.post(
          BASE_URL,
          headers: {
            "X-RapidAPI-Key" => api_key,
            "X-RapidAPI-Host" => "linkedin-jobs-search.p.rapidapi.com",
            "Content-Type" => "application/json"
          },
          body: {
            search_terms: company[:linkedin_search_terms] || company[:name],
            location: company[:linkedin_location] || "United States",
            page: "1"
          }.to_json
        )

        unless response.success?
          raise ConnectorError, "LinkedIn/RapidAPI returned #{response.code} for #{company[:name]}"
        end

        jobs = response.parsed_response || []
        jobs.map { |raw| normalize_job(raw, company) }
      end
    end

    private

    def normalize_job(raw, company)
      {
        external_id: raw["job_url"] || raw["id"],
        title: raw["job_title"],
        description: raw["job_description"] || "",
        location: raw["job_location"],
        department: nil,
        team: nil,
        url: raw["job_url"],
        company_id: company[:id],
        source: "linkedin",
        posted_at: raw["posted_date"]
      }
    end
  end
end
