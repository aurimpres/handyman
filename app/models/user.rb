class User < ApplicationRecord
  has_secure_password
  has_many :auth_sessions, dependent: :destroy
  has_many :reviews, dependent: :destroy
  has_many :favorites, dependent: :destroy
  has_many :favorited_guides, through: :favorites, source: :guide
  # On account deletion we keep shared Q&A (anonymized) but drop the private
  # history. Handled explicitly in a before_destroy (no `dependent:`) so the
  # delete/nullify ordering is unambiguous.
  has_many :ai_interactions
  has_one :specialist_profile, dependent: :destroy
  has_many :home_items, dependent: :destroy
  has_many :maintenance_reminders, dependent: :destroy
  has_many :guide_requests, dependent: :destroy
  has_many :recovery_codes, dependent: :destroy
  has_many :trusted_devices, dependent: :destroy
  has_many :job_requests, dependent: :destroy

  encrypts :otp_secret

  # Free photo analyses granted to a brand-new account so the AI works a few
  # times before any purchase (mirrors the anonymous free allowance).
  WELCOME_CREDITS = 5

  before_destroy :handle_ai_interactions_on_delete

  # An approved specialist (account vetted by an admin). Users without a profile,
  # or with a pending/rejected one, are not specialists.
  def specialist?
    specialist_profile&.approved?
  end

  # Email notification categories (opt-out, default on). Each maps to a
  # notify_<category> boolean column. Mailers check `notify?` before sending.
  NOTIFICATION_CATEGORIES = %w[maintenance guide_requests specialist admin updates].freeze

  def notify?(category)
    public_send("notify_#{category}")
  end

  # Admins who opted in to admin-activity emails (new applications/requests).
  scope :notifiable_admins, -> { where(admin: true, notify_admin: true) }

  # Users who opted in to site-update broadcasts (new guides, announcements).
  scope :notifiable_updates, -> { where(notify_updates: true) }

  def ai_consented?
    ai_consent_at.present?
  end

  # Atomically spend one credit; never drops below zero under concurrency.
  # Returns true if a credit was spent.
  def spend_credit!
    with_lock do
      return false unless credits.positive?
      decrement!(:credits)
    end
    true
  end

  normalizes :email_address, with: -> e { e.strip.downcase }

  validates :email_address, presence: true, uniqueness: true,
                            format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :credits, numericality: { greater_than_or_equal_to: 0 }

  # ── Email verification ──────────────────────────────────────────

  def email_verified?
    email_verified_at.present?
  end

  def generate_email_verification!
    update!(
      email_verification_code:  rand(100_000..999_999).to_s,
      email_verification_token: SecureRandom.urlsafe_base64(32)
    )
    ::UserMailer.email_verification(self).deliver_now
  end

  def verify_email_by_code!(code)
    return false if email_verification_code.blank? || email_verification_code != code.to_s.strip
    update!(email_verified_at: Time.current, email_verification_code: nil, email_verification_token: nil)
    true
  end

  def verify_email_by_token!(token)
    return false if email_verification_token.blank? || email_verification_token != token
    update!(email_verified_at: Time.current, email_verification_code: nil, email_verification_token: nil)
    true
  end

  # ── Password reset ──────────────────────────────────────────────
  # The reset *link* uses Rails' built-in signed token (has_secure_password
  # auto-adds `password_reset_token` / `find_by_password_reset_token`, 15-min
  # expiry, invalidated when the password changes). The 6-digit `code` is the
  # alternate path and carries its own expiry. We align the code to the token's
  # 15-minute window so both paths stay consistent.

  def generate_password_reset!
    update!(
      password_reset_code:       rand(100_000..999_999).to_s,
      password_reset_expires_at: 15.minutes.from_now
    )
    ::UserMailer.password_reset(self).deliver_now
  end

  def password_reset_code_valid?
    password_reset_expires_at.present? && password_reset_expires_at > Time.current
  end

  def verify_password_reset_code!(code)
    password_reset_code_valid? && password_reset_code == code.to_s.strip
  end

  def clear_password_reset!
    update!(password_reset_code: nil, password_reset_expires_at: nil)
  end

  # ── Two-factor auth ────────────────────────────────────────────
  # Admins must use TOTP (authenticator app); any user may opt into email OTP.
  TOTP_ISSUER   = "Cum Dreg".freeze
  OTP_VALIDITY  = 10.minutes
  RECOVERY_CODE_COUNT = 10

  def two_factor_required?
    # Dev convenience only: set SKIP_TWO_FACTOR=true in the local compose to log in
    # with just a password. MUST never be set in production (prod compose doesn't).
    return false if ENV["SKIP_TWO_FACTOR"] == "true"

    admin? || email_otp_enabled?
  end

  def totp_enabled?
    totp_confirmed_at.present?
  end

  # An admin who hasn't finished authenticator setup yet (forced on next login).
  def totp_setup_required?
    admin? && !totp_enabled?
  end

  # Which challenge to present after a correct password.
  def two_factor_method
    return :totp  if totp_enabled?
    return :email if email_otp_enabled?
    nil
  end

  # --- TOTP ---
  def provision_otp_secret!
    update!(otp_secret: ROTP::Base32.random)
  end

  def otp_provisioning_uri
    ROTP::TOTP.new(otp_secret, issuer: TOTP_ISSUER).provisioning_uri(email_address)
  end

  def verify_totp(code)
    return false if otp_secret.blank? || code.blank?

    # `after:` rejects any code whose time-step was already consumed, so a single
    # code can't be replayed within its ~90s window. `verify` returns the matched
    # step's Unix time, which we persist as the new high-water mark.
    matched_at = ROTP::TOTP.new(otp_secret, issuer: TOTP_ISSUER).verify(
      code.to_s.strip, drift_behind: 30, drift_ahead: 30,
      after: (Time.at(last_totp_at) if last_totp_at)
    )
    return false unless matched_at

    update_column(:last_totp_at, matched_at)
    true
  end

  def confirm_totp!(code)
    return false unless verify_totp(code)
    update!(totp_confirmed_at: Time.current)
    true
  end

  def disable_totp!
    recovery_codes.delete_all
    update!(otp_secret: nil, totp_confirmed_at: nil)
  end

  # --- Email OTP ---
  def generate_login_otp!
    code = format("%06d", SecureRandom.random_number(1_000_000))
    update!(login_otp_digest: self.class.otp_digest(code), login_otp_sent_at: Time.current)
    code
  end

  def verify_login_otp(code)
    return false if login_otp_digest.blank? || login_otp_sent_at.blank? || code.blank?
    return false if login_otp_sent_at < OTP_VALIDITY.ago
    ActiveSupport::SecurityUtils.secure_compare(login_otp_digest, self.class.otp_digest(code.to_s.strip))
  end

  def clear_login_otp!
    update!(login_otp_digest: nil, login_otp_sent_at: nil)
  end

  # --- Recovery codes ---
  # Returns the plaintext codes (shown once); only digests are stored.
  def regenerate_recovery_codes!
    recovery_codes.delete_all
    plain = Array.new(RECOVERY_CODE_COUNT) { SecureRandom.alphanumeric(10).downcase }
    plain.each { |code| recovery_codes.create!(code_digest: self.class.otp_digest(code)) }
    plain
  end

  def consume_recovery_code(code)
    return false if code.blank?
    target = self.class.otp_digest(code.to_s.strip.downcase)
    rc = recovery_codes.active.find do |r|
      ActiveSupport::SecurityUtils.secure_compare(r.code_digest, target)
    end
    return false unless rc
    rc.update!(consumed_at: Time.current)
    true
  end

  def self.otp_digest(value)
    OpenSSL::Digest::SHA256.hexdigest(value.to_s)
  end

  private

  # GDPR: drop private AI history, keep shared Q&A as anonymous public content.
  def handle_ai_interactions_on_delete
    ai_interactions.where(shared: false).delete_all
    ai_interactions.where(shared: true).update_all(user_id: nil)
  end
end
