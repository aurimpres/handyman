class SpecialistProfilesController < ApplicationController
  before_action :require_authentication
  before_action :require_email_verified
  before_action :set_profile

  def new
    # Already applied → send them to their profile editor.
    return redirect_to edit_specialist_profile_path if @profile
    @profile = current_user.build_specialist_profile
  end

  def create
    return redirect_to edit_specialist_profile_path if @profile

    @profile = current_user.build_specialist_profile(profile_params)
    @profile.status = :pending
    if @profile.save
      redirect_to edit_specialist_profile_path,
                  notice: "Cererea a fost trimisă. Un administrator îți va verifica și aproba contul."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    redirect_to new_specialist_profile_path and return unless @profile
  end

  def update
    return redirect_to new_specialist_profile_path unless @profile

    if @profile.update(profile_params)
      redirect_to edit_specialist_profile_path, notice: "Profil actualizat."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_profile
    @profile = current_user.specialist_profile
  end

  # Status/featured are admin-controlled and deliberately not permitted here.
  def profile_params
    params.require(:specialist_profile).permit(
      :display_name, :category, :phone, :phone_public, :website, :address, :description,
      credentials: []
    )
  end
end
