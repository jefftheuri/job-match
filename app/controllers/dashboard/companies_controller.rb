module Dashboard
  class CompaniesController < DashboardController
    def index
      @companies = companies_repo.all
    end

    def show
      @company = companies_repo.find(params[:id])
      redirect_to dashboard_companies_path, alert: "Company not found" unless @company
    end

    def new
      @company = {}
    end

    def create
      @company = companies_repo.create(attributes: company_params)
      redirect_to dashboard_company_path(@company[:id]), notice: "Company created successfully."
    rescue => e
      flash.now[:alert] = "Error creating company: #{e.message}"
      @company = company_params
      render :new, status: :unprocessable_entity
    end

    def edit
      @company = companies_repo.find(params[:id])
      redirect_to dashboard_companies_path, alert: "Company not found" unless @company
    end

    def update
      @company = companies_repo.update(params[:id], attributes: company_params)
      if @company
        redirect_to dashboard_company_path(@company[:id]), notice: "Company updated successfully."
      else
        redirect_to dashboard_companies_path, alert: "Company not found."
      end
    rescue => e
      flash.now[:alert] = "Error updating company: #{e.message}"
      @company = companies_repo.find(params[:id]) || company_params
      render :edit, status: :unprocessable_entity
    end

    def destroy
      if companies_repo.delete(params[:id])
        redirect_to dashboard_companies_path, notice: "Company deleted."
      else
        redirect_to dashboard_companies_path, alert: "Company not found."
      end
    end

    private

    def company_params
      params.require(:company).permit(
        :name, :connector_type, :lever_id, :greenhouse_id,
        :linkedin_search_terms, :linkedin_location, :active
      ).to_h.symbolize_keys
    end
  end
end
