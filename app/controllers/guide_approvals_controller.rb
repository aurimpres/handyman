class GuideApprovalsController < ApplicationController
  before_action :require_authentication
  before_action :require_specialist

  # A specialist marks a guide as reviewed. It stays private until an admin
  # confirms it (GuideApproval#confirmed_by_admin).
  def create
    guide = Guide.find_by_slug!(params[:guide_slug])
    current_user.specialist_profile.guide_approvals.find_or_create_by!(guide: guide)
    redirect_to guide_path(guide), notice: "Revizuirea ta a fost trimisă spre confirmare."
  end

  def destroy
    approval = current_user.specialist_profile.guide_approvals.find(params[:id])
    guide = approval.guide
    approval.destroy
    redirect_to guide_path(guide), notice: "Ai retras revizuirea."
  end
end
