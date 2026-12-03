class GuidesController < ApplicationController
  LANDING_LIMIT = 5

  def index
    @guides = Guide.best_rated
    @guides = @guides.by_category(params[:category]) if params[:category].present?
    @guides = @guides.limit(LANDING_LIMIT)
    @identify_enabled = PartIdentifier.configured?
  end

  def show
    @guide       = Guide.find_by_slug!(params[:slug])
    @reviews     = @guide.reviews.includes(:user).order(created_at: :desc)
    @user_review = current_user && @guide.reviews.find_by(user: current_user)
  end
end
