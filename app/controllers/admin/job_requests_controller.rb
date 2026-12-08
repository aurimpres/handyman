module Admin
  class JobRequestsController < BaseController
    def index
      @job_requests = JobRequest.includes(:specialist_profile, :user).recent
    end
  end
end
