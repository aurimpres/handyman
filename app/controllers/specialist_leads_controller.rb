# A specialist's in-app inbox of job requests (fișe) sent to them.
class SpecialistLeadsController < ApplicationController
  before_action :require_authentication

  def index
    @profile = current_user.specialist_profile
    unless @profile&.approved?
      return redirect_to root_path, alert: "Doar specialiștii aprobați au acces aici."
    end
    @job_requests = @profile.job_requests.recent.with_attached_photo
  end
end
