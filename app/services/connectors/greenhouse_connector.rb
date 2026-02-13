module Connectors
  class GreenhouseConnector < BaseConnector
    BASE_URL = "https://boards-api.greenhouse.io/v1/boards".freeze

    def fetch_jobs(company)
      safe_request do
        # Greenhouse public job board API: GET /v1/boards/{board_token}/jobs?content=true
        response = self.class.get(
          "#{BASE_URL}/#{company[:greenhouse_id]}/jobs",
          query: { content: true }
        )

        unless response.success?
          raise ConnectorError, "Greenhouse API returned #{response.code} for #{company[:name]}"
        end

        jobs = response.parsed_response["jobs"] || []
        jobs.map { |raw| normalize_job(raw, company) }
      end
    end

    private

    def normalize_job(raw, company)
      location = raw.dig("location", "name")
      departments = (raw["departments"] || []).map { |d| d["name"] }.join(", ")

      {
        external_id: raw["id"].to_s,
        title: raw["title"],
        description: raw.dig("content") || "",
        location: location,
        department: departments,
        team: nil,
        url: raw["absolute_url"],
        company_id: company[:id],
        source: "greenhouse",
        posted_at: raw["updated_at"]
      }
    end
  end
end
