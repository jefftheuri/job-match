module Dashboard
  class RolesController < DashboardController
    def index
      @roles = roles_repo.all
    end

    def show
      @role = roles_repo.find(params[:id])
      redirect_to dashboard_roles_path, alert: "Role not found" unless @role
    end

    def new
      @role = { keywords: [] }
    end

    def create
      @role = roles_repo.create(attributes: role_params)
      redirect_to dashboard_role_path(@role[:id]), notice: "Role created successfully."
    rescue => e
      flash.now[:alert] = "Error creating role: #{e.message}"
      @role = role_params
      render :new, status: :unprocessable_entity
    end

    def edit
      @role = roles_repo.find(params[:id])
      redirect_to dashboard_roles_path, alert: "Role not found" unless @role
    end

    def update
      @role = roles_repo.update(params[:id], attributes: role_params)
      if @role
        redirect_to dashboard_role_path(@role[:id]), notice: "Role updated successfully."
      else
        redirect_to dashboard_roles_path, alert: "Role not found."
      end
    rescue => e
      flash.now[:alert] = "Error updating role: #{e.message}"
      @role = roles_repo.find(params[:id]) || role_params
      render :edit, status: :unprocessable_entity
    end

    def destroy
      if roles_repo.delete(params[:id])
        redirect_to dashboard_roles_path, notice: "Role deleted."
      else
        redirect_to dashboard_roles_path, alert: "Role not found."
      end
    end

    private

    def role_params
      permitted = params.require(:role).permit(:title, :active, :notification_email, :keywords_string)
      attrs = permitted.to_h.symbolize_keys
      if attrs.key?(:keywords_string)
        attrs[:keywords] = attrs.delete(:keywords_string).to_s.split(",").map(&:strip).reject(&:blank?)
      end
      attrs
    end
  end
end
