module Api
  class MatchesController < BaseController
    def index
      matches = if params[:role_id]
        repo.find_by_role(params[:role_id])
      elsif params[:run_id]
        repo.find_by_run(params[:run_id])
      else
        repo.all
      end

      render json: matches
    end

    def show
      match = repo.find(params[:id])
      return render_not_found unless match

      render json: match
    end

    private

    def repo
      @repo ||= MatchesRepository.new
    end
  end
end
