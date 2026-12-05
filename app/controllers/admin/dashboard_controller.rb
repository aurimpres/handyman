module Admin
  class DashboardController < BaseController
    def index
      @users_count     = User.count
      @admins_count    = User.where(admin: true).count
      @guides_count    = Guide.count
      @reviews_count   = Review.count
      @favorites_count = Favorite.count
      @shared_questions_count = AiInteraction.where(shared: true).count
      @recent_users    = User.order(created_at: :desc).limit(5)
    end
  end
end
