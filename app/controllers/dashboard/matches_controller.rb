module Dashboard
  class MatchesController < DashboardController
    def index
      @matches = if params[:role_id].present?
        matches_repo.find_by_role(params[:role_id])
      else
        matches_repo.all
      end

      @roles = roles_repo.all
      @matches_by_role = @matches.group_by { |m| m[:role_id] }
    end

    def show
      @match = matches_repo.find(params[:id])
      redirect_to dashboard_matches_path, alert: "Match not found" and return unless @match

      @job = jobs_repo.find(@match[:job_id])
      @role = roles_repo.find(@match[:role_id])
    end
  end
end
