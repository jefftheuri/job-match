module Dashboard
  class OverviewController < DashboardController
    def index
      @companies = companies_repo.all
      @roles = roles_repo.all
      @recent_matches = matches_repo.all.last(10)
      @last_run = runs_repo.latest
      @jobs_count = jobs_repo.all.size
    end
  end
end
