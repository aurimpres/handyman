class EmailVerificationsController < ApplicationController
  # Identity here comes from EITHER a real session (a logged-in but unverified
  # user, e.g. redirected by require_email_verified) OR the pending-verification
  # state set at registration. verify_by_token is public — the email link must
  # work from any device, signed in or not.
  before_action :set_verifying_user, except: :verify_by_token

  rate_limit to: 10, within: 5.minutes, only: :update,
             with: -> { redirect_to email_verification_path, alert: "Prea multe încercări. Așteaptă câteva minute." }
  rate_limit to: 3, within: 5.minutes, only: :resend,
             with: -> { redirect_to email_verification_path, alert: "Ai cerut deja un cod. Așteaptă câteva minute." }

  PENDING_TTL = 2.hours

  def show
  end

  def update
    if @verifying_user.verify_email_by_code!(params[:code])
      finish_verification(@verifying_user)
    else
      flash.now[:alert] = "Cod incorect. Încearcă din nou."
      render :show, status: :unprocessable_entity
    end
  end

  # Clicked from the verification email — may arrive on a logged-out device.
  def verify_by_token
    user = User.find_by(email_verification_token: params[:token].to_s.presence)
    if user&.verify_email_by_token!(params[:token])
      finish_verification(user)
    else
      redirect_to new_session_path, alert: "Link invalid sau expirat."
    end
  end

  def resend
    @verifying_user.generate_email_verification!
    redirect_to email_verification_path, notice: "Un nou cod a fost trimis."
  end

  private

  def set_verifying_user
    @verifying_user = current_user || pending_verification_user
    return if @verifying_user

    redirect_to new_session_path, alert: "Autentifică-te pentru a verifica emailul."
  end

  def pending_verification_user
    data = session[:pending_verification]
    return nil if data.blank? || Time.current.to_i - data["at"].to_i > PENDING_TTL.to_i

    User.find_by(id: data["uid"])
  end

  # A signed-in user stays signed in; a pending (just-registered) user must now
  # log in — we never auto-create a session for them.
  def finish_verification(user)
    session.delete(:pending_verification)
    if current_user&.id == user.id
      redirect_to root_path, notice: "Email verificat! Bun venit."
    else
      redirect_to new_session_path(email: user.email_address),
                  notice: "Email confirmat. Autentifică-te pentru a continua."
    end
  end
end
