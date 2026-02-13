module Connectors
  class BaseConnector
    include HTTParty

    class ConnectorError < StandardError; end

    def fetch_jobs(company)
      raise NotImplementedError, "#{self.class}#fetch_jobs must be implemented"
    end

    private

    def normalize_job(raw, company)
      raise NotImplementedError, "#{self.class}#normalize_job must be implemented"
    end

    def safe_request
      yield
    rescue HTTParty::Error, SocketError, Timeout::Error, Errno::ECONNREFUSED => e
      Rails.logger.error("[#{self.class.name}] HTTP error: #{e.message}")
      raise ConnectorError, "Failed to fetch jobs: #{e.message}"
    end
  end
end
