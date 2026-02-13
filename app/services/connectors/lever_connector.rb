module Connectors
  class LeverConnector < BaseConnector
    BASE_URL = "https://api.lever.co/v0/postings".freeze

    def fetch_jobs(company)
      safe_request do
        # Lever's public postings API: GET /v0/postings/{company}?mode=json
        response = self.class.get("#{BASE_URL}/#{company[:lever_id]}", query: { mode: "json" })

        unless response.success?
          raise ConnectorError, "Lever API returned #{response.code} for #{company[:name]}"
        end

        response.parsed_response.map { |raw| normalize_job(raw, company) }
      end
    end

    private

    def normalize_job(raw, company)
      {
        external_id: raw["id"],
        title: raw["text"],
        description: raw["descriptionPlain"] || raw["description"],
        location: raw.dig("categories", "location"),
        department: raw.dig("categories", "department"),
        team: raw.dig("categories", "team"),
        url: raw["hostedUrl"],
        company_id: company[:id],
        source: "lever",
        posted_at: raw["createdAt"] ? Time.at(raw["createdAt"] / 1000).iso8601 : nil
      }
    end
  end
end
