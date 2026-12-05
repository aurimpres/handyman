class ReviewsController < ApplicationController
  before_action :require_authentication
  before_action :set_guide

  def create
    review = @guide.reviews.find_or_initialize_by(user: current_user)
    review.assign_attributes(review_params)

    redirect_target = safe_redirect_target
    if review.save
      redirect_to redirect_target, notice: "Mulțumim pentru feedback!"
    else
      redirect_to redirect_target, alert: review.errors.full_messages.to_sentence
    end
  end

  def destroy
    @guide.reviews.where(user: current_user).destroy_all
    redirect_to guide_path(@guide), notice: "Feedback-ul tău a fost șters."
  end

  private

  def set_guide
    @guide = Guide.find_by_slug!(params[:guide_slug])
  end

  def review_params
    params.require(:review).permit(:helpful, :body, :finished_photo)
  end

  # Only allow redirecting back to an internal path (guards against open redirect
  # and protocol-relative //host URLs).
  def safe_redirect_target
    to = params[:redirect_to].to_s
    to.start_with?("/") && !to.start_with?("//") ? to : guide_path(@guide)
  end
end
