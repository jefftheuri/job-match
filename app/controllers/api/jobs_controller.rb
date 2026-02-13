module Api
  class JobsController < BaseController
    def index
      jobs = repo.recent(limit: params.fetch(:limit, 50).to_i)
      render json: jobs
    end

    def show
      job = repo.find(params[:id])
      return render_not_found unless job

      render json: job
    end

    private

    def repo
      @repo ||= JobsRepository.new
    end
  end
end
