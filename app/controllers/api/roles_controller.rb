module Api
  class RolesController < BaseController
    def index
      roles = repo.all
      render json: roles
    end

    def show
      role = repo.find(params[:id])
      return render_not_found unless role

      render json: role
    end

    def create
      role = repo.create(attributes: role_params)
      render json: role, status: :created
    end

    def update
      role = repo.update(params[:id], attributes: role_params)
      return render_not_found unless role

      render json: role
    end

    def destroy
      deleted = repo.delete(params[:id])
      return render_not_found unless deleted

      head :no_content
    end

    private

    def repo
      @repo ||= RolesRepository.new
    end

    def role_params
      permitted = params.require(:role).permit(:title, :active, keywords: [])
      permitted.to_h.symbolize_keys
    end
  end
end
