class GuidesController < ApplicationController
  LANDING_LIMIT = 5
  FOOTER_LIMIT  = 5

  before_action :set_footer_guides, only: %i[index catalog show]

  def index
    @guides = Guide.best_rated.includes(:steps)
    @guides = @guides.by_category(params[:category]) if params[:category].present?
    @guides = @guides.limit(LANDING_LIMIT)
    @identify_enabled = PartIdentifier.configured?
  end

  # Full browsable catalog: all guides, filterable by category and text search.
  def catalog
    @guides = Guide.best_rated.includes(:steps)
    @guides = @guides.by_category(params[:category]) if params[:category].present?

    if (q = params[:q].to_s.strip).present?
      @query  = q
      like    = "%#{q}%"
      @guides = @guides.where("title ILIKE :q OR description ILIKE :q", q: like)
    end

    @total = @guides.size
  end

  def show
    @guide       = Guide.find_by_slug!(params[:slug])
    @reviews     = @guide.reviews.includes(:user).with_attached_finished_photo.order(created_at: :desc)
    @user_review = current_user && @guide.reviews.find_by(user: current_user)
    @shared_questions = AiInteraction.public_shared.for_guide(@guide).limit(10)
    @confirmed_specialists = @guide.confirmed_specialists
    if current_user&.specialist?
      @my_approval = current_user.specialist_profile.guide_approvals.find_by(guide: @guide)
    end
  end

  private

  def set_footer_guides
    @footer_guides = Guide.best_rated.limit(FOOTER_LIMIT)
  end
end
