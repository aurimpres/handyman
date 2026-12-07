module Admin
  class GuideRequestsController < BaseController
    before_action :set_request, only: %i[generate reject]

    def index
      @requests = GuideRequest.includes(:user, :guide).recent
    end

    # Generate a guide with AI from the request and publish it, then notify the
    # user. Admin can refine the title/category before generating.
    def generate
      # Dedupe: a double-submit or replay must not generate a second guide and
      # re-blast the whole user base for an already-published request.
      if @request.published?
        return redirect_to admin_guide_requests_path, notice: "Cererea a fost deja procesată."
      end

      guide = GuideGenerator.call(
        title:    params[:title].presence || @request.query_text,
        category: Guide.categories.key?(params[:category]) ? params[:category] : "altele"
      )
      @request.update!(guide: guide, status: :published)
      if @request.user&.notify?("guide_requests")
        GuideRequestMailer.published(@request).deliver_later
      end
      # Announce the new guide to the opted-in user base (except the requester,
      # who already gets the personal email above).
      GuideBroadcastJob.perform_later(guide.id, except_user_id: @request.user_id)
      redirect_to admin_guide_requests_path, notice: "Ghid generat și publicat: #{guide.title}."
    rescue GuideGenerator::Error, StandardError => e
      redirect_to admin_guide_requests_path, alert: "Generarea a eșuat: #{e.message}"
    end

    def reject
      @request.update!(status: :rejected, notes: params[:notes])
      redirect_to admin_guide_requests_path, notice: "Cerere respinsă."
    end

    private

    def set_request
      @request = GuideRequest.find(params[:id])
    end
  end
end
