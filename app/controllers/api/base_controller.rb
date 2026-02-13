module Api
  class BaseController < ApplicationController
    rescue_from StandardError, with: :handle_internal_error

    private

    def handle_internal_error(error)
      Rails.logger.error("#{error.class}: #{error.message}")
      render json: { error: "Internal server error" }, status: :internal_server_error
    end

    def render_not_found
      render json: { error: "Not found" }, status: :not_found
    end
  end
end
