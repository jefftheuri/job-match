module Api
  class CompaniesController < BaseController
    def index
      companies = repo.all
      render json: companies
    end

    def show
      company = repo.find(params[:id])
      return render_not_found unless company

      render json: company
    end

    def create
      company = repo.create(attributes: company_params)
      render json: company, status: :created
    end

    def update
      company = repo.update(params[:id], attributes: company_params)
      return render_not_found unless company

      render json: company
    end

    def destroy
      deleted = repo.delete(params[:id])
      return render_not_found unless deleted

      head :no_content
    end

    private

    def repo
      @repo ||= CompaniesRepository.new
    end

    def company_params
      params.require(:company).permit(
        :name, :connector_type, :lever_id, :greenhouse_id,
        :linkedin_search_terms, :linkedin_location, :active
      ).to_h.symbolize_keys
    end
  end
end
