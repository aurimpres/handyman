require "test_helper"

class TwoFactorAuthTest < ActionDispatch::IntegrationTest
  setup { ActionMailer::Base.deliveries.clear }

  def latest_email_code
    ActionMailer::Base.deliveries.last.body.encoded[/\b\d{6}\b/]
  end

  # ── No 2FA: unchanged login ──
  test "a plain user logs in with just a password" do
    user = User.create!(email_address: "plain@ex.com", password: "password123")
    post session_path, params: { email_address: user.email_address, password: "password123" }
    assert_redirected_to root_url
  end

  # ── Email OTP ──
  test "email-otp user is challenged, emailed a code, then logs in" do
    user = User.create!(email_address: "eotp@ex.com", password: "password123", email_otp_enabled: true)
    post session_path, params: { email_address: user.email_address, password: "password123" }
    assert_redirected_to two_factor_challenge_path
    assert_equal 1, ActionMailer::Base.deliveries.size

    post two_factor_challenge_path, params: { code: latest_email_code }
    assert_redirected_to root_url
  end

  test "wrong email code is rejected" do
    user = User.create!(email_address: "eotp2@ex.com", password: "password123", email_otp_enabled: true)
    post session_path, params: { email_address: user.email_address, password: "password123" }
    post two_factor_challenge_path, params: { code: "000000" }
    assert_response :unprocessable_entity
  end

  test "a recovery code works when email is inaccessible" do
    user = User.create!(email_address: "eotp3@ex.com", password: "password123", email_otp_enabled: true)
    codes = user.regenerate_recovery_codes!
    post session_path, params: { email_address: user.email_address, password: "password123" }
    post two_factor_challenge_path, params: { code: codes.first }
    assert_redirected_to root_url
  end

  # ── Admin TOTP ──
  test "an admin is forced into TOTP setup on first login" do
    admin = User.create!(email_address: "adm@ex.com", password: "password123", admin: true)
    post session_path, params: { email_address: admin.email_address, password: "password123" }
    assert_redirected_to two_factor_setup_path

    get two_factor_setup_path
    assert_response :success
    post two_factor_setup_path, params: { code: ROTP::TOTP.new(admin.reload.otp_secret).now }
    assert_response :success # recovery codes page
    assert admin.reload.totp_enabled?
    assert_equal User::RECOVERY_CODE_COUNT, admin.recovery_codes.active.count
  end

  test "a wrong code during setup re-renders the QR" do
    admin = User.create!(email_address: "adm2@ex.com", password: "password123", admin: true)
    post session_path, params: { email_address: admin.email_address, password: "password123" }
    get two_factor_setup_path
    post two_factor_setup_path, params: { code: "000000" }
    assert_response :unprocessable_entity
    assert_not admin.reload.totp_enabled?
  end

  test "an enrolled admin is challenged for a TOTP code" do
    admin = User.create!(email_address: "adm3@ex.com", password: "password123", admin: true)
    admin.provision_otp_secret!
    admin.update!(totp_confirmed_at: Time.current)
    post session_path, params: { email_address: admin.email_address, password: "password123" }
    assert_redirected_to two_factor_challenge_path
    post two_factor_challenge_path, params: { code: ROTP::TOTP.new(admin.otp_secret).now }
    assert_redirected_to root_url
  end

  test "a TOTP code cannot be replayed" do
    user = User.create!(email_address: "replay@ex.com", password: "password123")
    user.provision_otp_secret!
    code = ROTP::TOTP.new(user.otp_secret).now
    assert user.verify_totp(code), "first use accepted"
    assert_not user.verify_totp(code), "same code rejected on reuse"
  end

  # ── Trusted device ──
  test "remember-this-device skips the challenge next login" do
    user = User.create!(email_address: "trust@ex.com", password: "password123", email_otp_enabled: true)
    post session_path, params: { email_address: user.email_address, password: "password123" }
    post two_factor_challenge_path, params: { code: latest_email_code, remember_device: "1" }
    assert_redirected_to root_url
    delete session_path # log out; trusted-device cookie persists

    post session_path, params: { email_address: user.email_address, password: "password123" }
    assert_redirected_to root_url # straight in, no challenge
  end

  # ── Pending-state safety ──
  test "the challenge is unreachable without a pending login" do
    get two_factor_challenge_path
    assert_redirected_to new_session_path
  end

  # ── Enabling email 2FA shows recovery codes ──
  test "enabling email 2FA shows recovery codes" do
    user = User.create!(email_address: "enable@ex.com", password: "password123")
    sign_in_as user
    patch two_factor_settings_path, params: { email_otp_enabled: "1" }
    assert_response :success
    assert user.reload.email_otp_enabled?
    assert_equal User::RECOVERY_CODE_COUNT, user.recovery_codes.active.count
  end

  # ── Admin reset backstop ──
  test "admin can reset a locked-out user's 2FA" do
    admin = User.create!(email_address: "resetadm@ex.com", password: "password123", admin: true)
    victim = User.create!(email_address: "victim@ex.com", password: "password123", email_otp_enabled: true)
    victim.regenerate_recovery_codes!
    sign_in_as admin

    patch reset_two_factor_admin_user_path(victim)
    victim.reload
    assert_not victim.email_otp_enabled?
    assert_equal 0, victim.recovery_codes.count
  end
end
