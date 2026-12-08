# A specialist's in-app inbox of job requests (fișe) sent to them.
class SpecialistLeadsController < ApplicationController
  before_action :require_authentication
  before_action :set_approved_profile

  def index
    @job_requests = @profile.job_requests.recent.with_attached_photo
  end

  # Specialist updates a request's status (accept / reject / ask details).
  def update
    job_request = @profile.job_requests.find(params[:id])
    if job_request.apply_status(params[:status])
      redirect_to specialist_leads_path, notice: "Statusul cererii a fost actualizat."
    else
      redirect_to specialist_leads_path, alert: "Status invalid."
    end
  end

  private

  def set_approved_profile
    @profile = current_user.specialist_profile
    return if @profile&.approved?

    redirect_to root_path, alert: "Doar specialiștii aprobați au acces aici."
  end
end
