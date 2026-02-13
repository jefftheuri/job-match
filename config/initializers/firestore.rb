require "google/cloud/firestore"

FIRESTORE = if Rails.env.test?
  nil # Stubbed in tests
else
  Google::Cloud::Firestore.new(
    project_id: ENV.fetch("GCP_PROJECT_ID"),
    credentials: ENV.fetch("GCP_CREDENTIALS", nil)
  )
end
