module Dashboard
  class JobsController < DashboardController
    def index
      @jobs = if params[:source].present?
        jobs_repo.where(:source, :==, params[:source])
      else
        jobs_repo.recent(limit: 100)
      end

      if params[:q].present?
        query = params[:q].downcase
        @jobs = @jobs.select { |j| j[:title].to_s.downcase.include?(query) || j[:company_name].to_s.downcase.include?(query) }
      end
    end

    def show
      @job = jobs_repo.find(params[:id])
      redirect_to dashboard_jobs_path, alert: "Job not found" unless @job
    end
  end
end
