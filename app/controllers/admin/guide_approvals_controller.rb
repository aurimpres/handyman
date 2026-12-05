module Admin
  class GuideApprovalsController < BaseController
    before_action :set_approval, only: %i[update destroy]

    def index
      @approvals = GuideApproval.includes(:guide, specialist_profile: :user)
                                .order(confirmed_by_admin: :asc, created_at: :desc)
    end

    # Toggle admin confirmation that a real specialist did the review.
    def update
      if @approval.confirmed_by_admin?
        @approval.unconfirm!
        notice = "Confirmare retrasă."
      else
        @approval.confirm!(current_user)
        notice = "Revizuire confirmată."
      end
      redirect_back fallback_location: admin_guide_approvals_path, notice: notice
    end

    def destroy
      @approval.destroy
      redirect_back fallback_location: admin_guide_approvals_path, notice: "Revizuire ștearsă."
    end

    private

    def set_approval
      @approval = GuideApproval.find(params[:id])
    end
  end
end
