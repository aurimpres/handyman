class SessionsController < ApplicationController
  rate_limit to: 10, within: 3.minutes, only: :create,
             with: -> { redirect_to new_session_path, alert: "Prea multe încercări. Încearcă din nou în câteva minute." }

  def new
  end

  def create
    user = User.authenticate_by(
      email_address: params[:email_address],
      password: params[:password]
    )
    if user
      if user.two_factor_required? && !trusted_device?(user)
        redirect_to begin_two_factor(user)
      else
        start_new_session_for user
        redirect_to after_authentication_url, notice: "Bine ai revenit!"
      end
    else
      flash.now[:alert] = "Email sau parolă incorectă."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    terminate_session
    redirect_to root_path, notice: "Ai ieșit din cont."
  end
end
