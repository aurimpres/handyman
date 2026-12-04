class FavoritesController < ApplicationController
  before_action :require_authentication

  def index
    @guides = current_user.favorited_guides.best_rated.includes(:steps)
  end

  def create
    current_user.favorites.find_or_create_by(guide: guide)
    render json: { favorited: true }
  end

  def destroy
    current_user.favorites.where(guide: guide).destroy_all
    render json: { favorited: false }
  end

  private

  def guide
    @guide ||= Guide.find_by_slug!(params[:guide_slug])
  end
end
