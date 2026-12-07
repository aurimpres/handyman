# Helpers for the second-factor step that sits between a correct password and a
# full session. The user is NOT authenticated during this window — identity is
# held in session[:pending_2fa] only.
module TwoFactor
  extend ActiveSupport::Concern

  PENDING_TTL        = 10.minutes
  TRUSTED_DEVICE_TTL = 30.days

  private

  # Call after a correct password when a second factor is required. Returns the
  # path to redirect to (forced TOTP setup for admins, else the code challenge).
  def begin_two_factor(user)
    session[:pending_2fa] = { "uid" => user.id, "at" => Time.current.to_i }
    if user.totp_setup_required?
      two_factor_setup_path
    else
      deliver_login_code(user) if user.two_factor_method == :email
      two_factor_challenge_path
    end
  end

  # The user mid-challenge, or nil if there's no (valid, unexpired) pending state.
  def pending_two_factor_user
    data = session[:pending_2fa]
    return nil if data.blank?
    return nil if Time.current.to_i - data["at"].to_i > PENDING_TTL.to_i

    User.find_by(id: data["uid"])
  end

  def clear_pending_two_factor
    session.delete(:pending_2fa)
  end

  # Promote the pending user to a real session (optionally remembering the device).
  def complete_two_factor(user, remember:)
    clear_pending_two_factor
    start_new_session_for(user)
    remember_device(user) if remember
  end

  def deliver_login_code(user)
    code = user.generate_login_otp!
    UserMailer.login_code(user, code).deliver_now
  end

  # ── Trusted device ("remember this device") ──
  def trusted_device?(user)
    raw = cookies.signed[:trusted_device]
    return false if raw.blank?

    device = user.trusted_devices.active.find_by(token_digest: User.otp_digest(raw))
    device&.update_column(:last_used_at, Time.current)
    device.present?
  end

  def remember_device(user)
    raw = SecureRandom.urlsafe_base64(32)
    user.trusted_devices.create!(
      token_digest: User.otp_digest(raw),
      expires_at:   TRUSTED_DEVICE_TTL.from_now,
      user_agent:   request.user_agent
    )
    cookies.signed.permanent[:trusted_device] = {
      value: raw, httponly: true, same_site: :lax
    }
  end
end
