# Account-page controls: users toggle email 2FA; admins regenerate recovery codes.
class TwoFactorSettingsController < ApplicationController
  before_action :require_authentication

  def update
    if params[:email_otp_enabled] == "1"
      current_user.update!(email_otp_enabled: true)
      # Show recovery codes once so losing email access isn't a lockout.
      @recovery_codes = current_user.regenerate_recovery_codes!
      render :recovery_codes
    else
      current_user.update!(email_otp_enabled: false)
      current_user.recovery_codes.delete_all
      redirect_to edit_password_path, notice: "Verificarea în doi pași pe email a fost dezactivată."
    end
  end

  def recovery_codes
    unless current_user.totp_enabled?
      return redirect_to edit_password_path, alert: "Autentificatorul nu este configurat."
    end
    @recovery_codes = current_user.regenerate_recovery_codes!
    render :recovery_codes
  end
end
