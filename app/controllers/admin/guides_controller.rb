module Admin
  class GuidesController < BaseController
    before_action :set_guide, only: %i[edit update destroy]

    def index
      @guides = Guide.order(created_at: :desc)
    end

    def edit; end

    def update
      if @guide.update(guide_params)
        redirect_to admin_guides_path, notice: "Ghid actualizat."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @guide.destroy
      redirect_to admin_guides_path, notice: "Ghid șters."
    end

    private

    def set_guide
      @guide = Guide.find_by_slug!(params[:slug])
    end

    def guide_params
      params.require(:guide).permit(
        :title, :description, :category, :difficulty, :estimated_time, :requires_power_off, :image,
        steps_attributes: %i[id position title instruction safety_gate gate_question image _destroy]
      )
    end
  end
end
