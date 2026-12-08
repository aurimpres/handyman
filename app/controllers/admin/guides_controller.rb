module Admin
  class GuidesController < BaseController
    before_action :set_guide, only: %i[edit update destroy]

    def index
      @guides = Guide.order(created_at: :desc)
    end

    def edit; end

    def update
      attrs = guide_params
      convert_recommended_url(attrs)

      if @guide.update(attrs)
        if @guide.recommended_product.present? && @guide.recommended_product_url.blank? && Profitshare.configured?
          GuideRecommendedProductJob.perform_later(@guide.id)
        end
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
        :recommended_product, :recommended_product_url,
        steps_attributes: %i[id position title instruction safety_gate gate_question image _destroy]
      )
    end

    # If an admin pastes a plain product URL, convert it to a Profitshare link.
    def convert_recommended_url(attrs)
      url = attrs[:recommended_product_url]
      return if url.blank? || !Profitshare.configured?

      link = Profitshare.new.affiliate_link(url, name: @guide.title)
      attrs[:recommended_product_url] = link if link.present?
    end
  end
end
