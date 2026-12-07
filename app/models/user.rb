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

  private

  # GDPR: drop private AI history, keep shared Q&A as anonymous public content.
  def handle_ai_interactions_on_delete
    ai_interactions.where(shared: false).delete_all
    ai_interactions.where(shared: true).update_all(user_id: nil)
  end
end
