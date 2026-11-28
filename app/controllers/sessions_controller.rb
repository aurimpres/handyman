class SessionsController < ApplicationController
  def new
  end

  def create
    user = User.authenticate_by(
      email_address: params[:email_address],
      password: params[:password]
    )
    if user
      start_new_session_for user
      redirect_to after_authentication_url, notice: "Bine ai revenit!"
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
