class RegistrationsController < ApplicationController
  def new
    @user = User.new
  end

  def create
    @user = User.new(registration_params)
    if @user.save
      begin
        @user.generate_email_verification!
      rescue => e
        Rails.logger.error "Email verification send failed: #{e.class}: #{e.message}"
      end
      start_new_session_for @user
      redirect_to email_verification_path, notice: "Cont creat! Verifică emailul pentru a continua."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def registration_params
    params.require(:user).permit(:email_address, :password, :password_confirmation)
  end
end
