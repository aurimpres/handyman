# A logged-in client sends a work order (fișă) to a chosen, available specialist.
class JobRequestsController < ApplicationController
  before_action :require_authentication
  before_action :set_specialist

  rate_limit to: 5, within: 10.minutes, only: :create,
             by: -> { current_user&.id },
             with: -> { redirect_to specialist_path(params[:specialist_slug]), alert: "Ai trimis prea multe cereri. Încearcă mai târziu." }

  def new
    return redirect_unavailable unless @specialist.available_for_leads?

    @job_request = @specialist.job_requests.new(
      problem_text:  params[:problem].to_s,
      contact_email: current_user.email_address
    )
  end

  def create
    return redirect_unavailable unless @specialist.available_for_leads?

    @job_request = @specialist.job_requests.new(job_request_params)
    @job_request.user     = current_user
    @job_request.category = @specialist.category
    @job_request.fisa     = WorkOrderComposer.call(
      problem_text: @job_request.problem_text, category: @specialist.category
    )

    if @job_request.save
      JobRequestMailer.to_specialist(@job_request).deliver_later
      JobRequestMailer.confirmation(@job_request).deliver_later if @job_request.contact_email.present?
      redirect_to specialist_path(@specialist),
                  notice: "Fișa a fost trimisă către #{@specialist.display_name}. Te va contacta."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def set_specialist
    @specialist = SpecialistProfile.approved.find_by!(slug: params[:specialist_slug])
  end

  def redirect_unavailable
    redirect_to specialist_path(@specialist), alert: "Acest specialist nu primește cereri momentan — poți să-l suni direct."
  end

  def job_request_params
    params.require(:job_request).permit(:problem_text, :contact_name, :contact_phone, :contact_email, :photo)
  end
end
