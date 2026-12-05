class PasswordResetsController < ApplicationController
  rate_limit to: 5, within: 10.minutes, only: :create,
             with: -> { redirect_to new_password_reset_path, alert: "Prea multe cereri. Încearcă mai târziu." }
  rate_limit to: 5, within: 5.minutes, only: :verify_code,
             with: -> { redirect_to new_password_reset_path, alert: "Prea multe încercări. Reia resetarea." }

  def new
  end

  def create
    user = User.find_by(email_address: params[:email_address].to_s.strip.downcase)
    user&.generate_password_reset!
    # Always show the same message to prevent email enumeration. The token (when
    # a user exists) carries identity to the code-entry page for the code path.
    redirect_to check_password_resets_path(token: user&.password_reset_token),
                notice: "Dacă adresa există, vei primi un email cu codul de resetare."
  end

  def check
  end

  def verify_code
    user = User.find_by_password_reset_token(params[:token])
    if user&.verify_password_reset_code!(params[:code])
      redirect_to edit_password_reset_path(token: user.password_reset_token)
    else
      flash.now[:alert] = "Cod incorect sau expirat."
      render :check, status: :unprocessable_entity
    end
  end

  def edit
    @user = User.find_by_password_reset_token(params[:token])
    redirect_to new_password_reset_path, alert: "Link invalid sau expirat." unless @user
  end

  def update
    @user = User.find_by_password_reset_token(params[:token])
    unless @user
      return redirect_to new_password_reset_path, alert: "Link invalid sau expirat."
    end

    if @user.update(password: params[:password], password_confirmation: params[:password_confirmation])
      @user.clear_password_reset!
      start_new_session_for @user
      redirect_to root_path, notice: "Parola a fost resetată. Ești autentificat."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def verify_by_token
    @user = User.find_by_password_reset_token(params[:token])
    if @user
      redirect_to edit_password_reset_path(token: @user.password_reset_token)
    else
      redirect_to new_password_reset_path, alert: "Link invalid sau expirat."
    end
  end
end
