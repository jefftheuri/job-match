require "google/cloud/firestore"

FIRESTORE = if Rails.env.test?
  nil # Stubbed in tests
elsif ENV["GCP_PROJECT_ID"].present?
  Google::Cloud::Firestore.new(
    project_id: ENV.fetch("GCP_PROJECT_ID"),
    credentials: ENV.fetch("GCP_CREDENTIALS", nil)
  )
else
  Rails.logger.warn("[Firestore] GCP_PROJECT_ID not set — Firestore is unavailable. Set it in .env for full functionality.")
  nil
end
