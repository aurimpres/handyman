# The post-password second-factor prompt (TOTP code, email code, or a recovery
# code). Runs in the pending state — the user isn't logged in until it passes.
class TwoFactorChallengesController < ApplicationController
  before_action :set_pending_user

  rate_limit to: 5, within: 1.minute, only: :create,
             by: -> { session.dig(:pending_2fa, "uid") || request.remote_ip },
             with: -> { redirect_to two_factor_challenge_path, alert: "Prea multe încercări. Așteaptă un minut." }

  # Cap resends so a valid-password actor can't mail-bomb the account's inbox.
  rate_limit to: 3, within: 5.minutes, only: :resend,
             by: -> { session.dig(:pending_2fa, "uid") || request.remote_ip },
             with: -> { redirect_to two_factor_challenge_path, alert: "Ai cerut prea multe coduri. Încearcă din nou în câteva minute." }

  def show
    @method = @user.two_factor_method
  end

  def create
    if verify_second_factor(params[:code])
      complete_two_factor(@user, remember: params[:remember_device] == "1")
      redirect_to after_authentication_url, notice: "Bine ai revenit!"
    else
      @method = @user.two_factor_method
      flash.now[:alert] = "Cod invalid. Mai încearcă."
      render :show, status: :unprocessable_entity
    end
  end

  # Re-send the email code (email method only).
  def resend
    deliver_login_code(@user) if @user.two_factor_method == :email
    redirect_to two_factor_challenge_path, notice: "Ți-am trimis un cod nou pe email."
  end

  private

  def set_pending_user
    @user = pending_two_factor_user
    redirect_to new_session_path, alert: "Sesiune expirată. Autentifică-te din nou." if @user.nil?
  end

  # A recovery code is accepted for either method, so a user who loses access to
  # their email (or authenticator) can still get in.
  def verify_second_factor(code)
    primary =
      case @user.two_factor_method
      when :totp  then @user.verify_totp(code)
      when :email then @user.verify_login_otp(code).tap { |ok| @user.clear_login_otp! if ok }
      else false
      end
    primary || @user.consume_recovery_code(code)
  end
end
