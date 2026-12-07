class GuideRequestsController < ApplicationController
  before_action :require_authentication

  def index
    @requests = current_user.guide_requests.recent
  end

  def create
    @request = current_user.guide_requests.build(request_params)
    if @request.save
      notify_admins_of_new_request
      redirect_to guide_requests_path, notice: "Cererea ta a fost trimisă. Te anunțăm când ghidul e gata."
    else
      @requests = current_user.guide_requests.recent
      render :index, status: :unprocessable_entity
    end
  end

  private

  def notify_admins_of_new_request
    User.notifiable_admins.find_each do |admin|
      AdminMailer.new_guide_request(@request, admin).deliver_later
    end
  end

  def request_params
    params.require(:guide_request).permit(:query_text)
  end
end
