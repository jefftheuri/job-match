class DashboardController < ActionController::Base
  layout "dashboard"

  private

  def companies_repo
    @companies_repo ||= CompaniesRepository.new
  end

  def roles_repo
    @roles_repo ||= RolesRepository.new
  end

  def jobs_repo
    @jobs_repo ||= JobsRepository.new
  end

  def matches_repo
    @matches_repo ||= MatchesRepository.new
  end

  def runs_repo
    @runs_repo ||= RunsRepository.new
  end
end
