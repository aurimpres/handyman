# "Cererile mele" — a client's own sent fișe and their current status.
class ClientRequestsController < ApplicationController
  before_action :require_authentication

  def index
    @job_requests = current_user.job_requests
                                .recent
                                .includes(:specialist_profile)
  end
end
