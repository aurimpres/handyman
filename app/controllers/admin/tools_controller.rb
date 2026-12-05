module Admin
  class ToolsController < BaseController
    before_action :set_tool, only: %i[edit update]

    def index
      @tools = Tool.order(:name)
    end

    def edit; end

    def update
      if @tool.update(tool_params)
        redirect_to admin_tools_path, notice: "Unealtă actualizată."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    private

    def set_tool
      @tool = Tool.find(params[:id])
    end

    def tool_params
      params.require(:tool).permit(:name, :category, :description, :affiliate_url)
    end
  end
end
