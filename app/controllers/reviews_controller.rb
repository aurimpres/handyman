class ReviewsController < ApplicationController
  before_action :require_authentication
  before_action :set_guide

  def create
    review = @guide.reviews.find_or_initialize_by(user: current_user)
    review.assign_attributes(review_params)

    if review.save
      redirect_to guide_path(@guide), notice: "Recenzia ta a fost salvată."
    else
      redirect_to guide_path(@guide), alert: review.errors.full_messages.to_sentence
    end
  end

  def destroy
    @guide.reviews.where(user: current_user).destroy_all
    redirect_to guide_path(@guide), notice: "Recenzia ta a fost ștearsă."
  end

  private

  def set_guide
    @guide = Guide.find_by_slug!(params[:guide_slug])
  end

  def review_params
    params.require(:review).permit(:rating, :body)
  end
end
