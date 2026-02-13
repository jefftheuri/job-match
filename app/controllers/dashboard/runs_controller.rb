module Dashboard
  class RunsController < DashboardController
    def index
      @runs = runs_repo.all.sort_by { |r| r[:created_at].to_s }.reverse
    end

    def show
      @run = runs_repo.find(params[:id])
      redirect_to dashboard_runs_path, alert: "Run not found" and return unless @run

      @matches = matches_repo.find_by_run(@run[:id])
    end

    def trigger
      result = Runs::Orchestrator.new(email_service: Notifications::EmailService.new).execute
      redirect_to dashboard_run_path(result[:run_id]), notice: "Run completed successfully."
    rescue => e
      redirect_to dashboard_runs_path, alert: "Run failed: #{e.message}"
    end
  end
end
