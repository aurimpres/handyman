class SpecialistsController < ApplicationController
  before_action :set_profile, only: %i[show contact]

  def index
    @profiles = SpecialistProfile.listed
    @profiles = @profiles.by_category(params[:category]) if SpecialistProfile::CATEGORIES.include?(params[:category])
    @profiles = @profiles.by_county(params[:county])     if SpecialistProfile::COUNTIES.include?(params[:county])
  end

  def show
    @guides = @profile.confirmed_guides.order(:title)
  end

  # Records a "Cheamă acum" click and returns the phone number (reveal-on-click
  # keeps the raw number out of the initial HTML and powers call tracking).
  def contact
    @profile.increment!(:call_clicks_count)
    if @profile.phone_public? && @profile.phone.present?
      render json: { phone: @profile.phone }
    else
      head :no_content
    end
  end

  private

  # Only approved specialists are publicly visible; anything else is a 404.
  def set_profile
    @profile = SpecialistProfile.approved.find_by!(slug: params[:slug])
  end
end
