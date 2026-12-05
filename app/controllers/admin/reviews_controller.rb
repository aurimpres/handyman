module Admin
  class ReviewsController < BaseController
    def index
      @reviews = Review.includes(:user, :guide)
                       .with_attached_finished_photo
                       .order(created_at: :desc)
    end

    def destroy
      Review.find(params[:id]).destroy
      redirect_to admin_reviews_path, notice: "Feedback șters."
    end
  end
end
