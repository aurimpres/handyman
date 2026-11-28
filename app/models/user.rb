class User < ApplicationRecord
  has_secure_password
  has_many :auth_sessions, dependent: :destroy

  normalizes :email_address, with: -> e { e.strip.downcase }

  validates :email_address, presence: true, uniqueness: true,
                            format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :credits, numericality: { greater_than_or_equal_to: 0 }
end
