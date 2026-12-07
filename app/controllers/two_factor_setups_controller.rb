# Admin TOTP enrolment (forced on first login). Runs in the pending state: shows
# the authenticator QR, confirms a code, then reveals one-time recovery codes.
class TwoFactorSetupsController < ApplicationController
  before_action :set_pending_user

  def show
    @user.provision_otp_secret! if @user.otp_secret.blank?
    @qr_svg = totp_qr_svg(@user)
  end

  def create
    if @user.confirm_totp!(params[:code])
      @recovery_codes = @user.regenerate_recovery_codes!
      complete_two_factor(@user, remember: false)
      render :done # shows the recovery codes once, then a link into the app
    else
      @qr_svg = totp_qr_svg(@user)
      flash.now[:alert] = "Cod invalid. Verifică ora telefonului și mai încearcă."
      render :show, status: :unprocessable_entity
    end
  end

  private

  def set_pending_user
    @user = pending_two_factor_user
    redirect_to new_session_path, alert: "Sesiune expirată. Autentifică-te din nou." if @user.nil?
  end

  def totp_qr_svg(user)
    RQRCode::QRCode.new(user.otp_provisioning_uri)
                   .as_svg(module_size: 4, use_path: true, viewbox: true)
                   .html_safe
  end
end
