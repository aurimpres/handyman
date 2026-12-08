# A logged-in user manages their OWN specialist profile here: submit the initial
# application (status stays :pending until an admin approves) and edit their
# public details. Admin-only concerns — status, featured, approval metadata —
# are never exposed through this controller.
class SpecialistApplicationsController < ApplicationController
  before_action :require_authentication
  before_action :set_profile

  # Status / landing page for the user's application.
  def show
    redirect_to new_specialist_application_path and return if @profile.nil?
  end

  def new
    redirect_to specialist_application_path and return if @profile
    @profile = current_user.build_specialist_profile
  end

  def create
    @profile = current_user.build_specialist_profile(application_params)
    @profile.status = :pending
    if @profile.save
      notify_admins_of_new_application
      redirect_to specialist_application_path,
                  notice: "Cererea ta a fost trimisă. Îți verificăm datele și revenim."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    redirect_to new_specialist_application_path and return if @profile.nil?
  end

  def update
    redirect_to new_specialist_application_path and return if @profile.nil?
    if @profile.update(application_params)
      redirect_to specialist_application_path, notice: "Datele au fost actualizate."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def notify_admins_of_new_application
    User.notifiable_admins.find_each do |admin|
      AdminMailer.new_specialist_application(@profile, admin).deliver_later
    end
  end

  def set_profile
    @profile = current_user.specialist_profile
  end

  # Only fields the specialist controls. Status/featured/approval are admin-only.
  def application_params
    params.require(:specialist_profile).permit(
      :display_name, :category, :credential_type, :county, :accepts_leads,
      :phone, :phone_public, :website, :address, :description, credentials: []
    )
  end
end
