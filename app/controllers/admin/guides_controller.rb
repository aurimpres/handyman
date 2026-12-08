module Admin
  class GuidesController < BaseController
    before_action :set_guide, only: %i[edit update destroy announce]

    # Same guard as the general broadcast tool: an admin (or runaway script) can't
    # fire more than a couple of mass emails per 5 minutes.
    rate_limit to: 2, within: 5.minutes, only: :announce,
               by: -> { current_user&.id },
               with: -> { redirect_to admin_guides_path, alert: "Prea multe anunțuri într-un timp scurt. Încearcă din nou în câteva minute." }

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

    # Deliberately email the "new guide" announcement to opted-in users. Guarded by
    # announced_at so it can't be fired twice by accident.
    def announce
      if @guide.announced_at.present?
        return redirect_to admin_guides_path, alert: "Ghidul a fost deja anunțat pe #{@guide.announced_at.strftime("%d.%m.%Y")}."
      end

      GuideBroadcastJob.perform_later(@guide.id)
      @guide.update_column(:announced_at, Time.current)
      redirect_to admin_guides_path, notice: "Anunț trimis către #{User.notifiable_updates.count} utilizatori."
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
