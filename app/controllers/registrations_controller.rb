class RegistrationsController < ApplicationController
  rate_limit to: 5, within: 10.minutes, only: :create,
             with: -> { redirect_to new_registration_path, alert: "Prea multe încercări. Încearcă mai târziu." }

  def new
    @user = User.new
  end

  def create
    @user = User.new(registration_params)
    @user.credits = User::WELCOME_CREDITS
    if @user.save
      begin
        @user.generate_email_verification!
      rescue => e
        Rails.logger.error "Email verification send failed: #{e.class}: #{e.message}"
      end
      start_new_session_for @user
      import_saved_repair_session(@user)
      redirect_to email_verification_path, notice: "Cont creat! Verifică emailul pentru a continua."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def registration_params
    params.require(:user).permit(:email_address, :password, :password_confirmation)
  end

  # If the user came here from a finished repair session (chose "save"), favorite
  # the guide and import the AI conversation into their new private history.
  def import_saved_repair_session(user)
    id = session.delete(:save_repair_session_id)
    return unless id

    RepairSession.find_by(id: id)&.save_for!(user)
  rescue StandardError => e
    Rails.logger.warn "Repair session import failed: #{e.class}: #{e.message}"
  end
end
