class GuideRequestsController < ApplicationController
  before_action :require_authentication

  def index
    @requests = current_user.guide_requests.recent
  end

  def create
    @request = current_user.guide_requests.build(request_params)
    if @request.save
      redirect_to guide_requests_path, notice: "Cererea ta a fost trimisă. Te anunțăm când ghidul e gata."
    else
      @requests = current_user.guide_requests.recent
      render :index, status: :unprocessable_entity
    end
  end

  private

  def request_params
    params.require(:guide_request).permit(:query_text)
  end
end
