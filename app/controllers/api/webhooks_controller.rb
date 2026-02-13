module Api
  class WebhooksController < BaseController
    def run
      result = Runs::Orchestrator.new(email_service: Notifications::EmailService.new).execute
      render json: { status: "completed", run_id: result[:run_id], stats: result[:stats] }
    rescue => e
      Rails.logger.error("[Webhook] Orchestrator failed: #{e.message}")
      render json: { status: "failed", error: e.message }, status: :internal_server_error
    end
  end
end
