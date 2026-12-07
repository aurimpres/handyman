class TrustedDevice < ApplicationRecord
  belongs_to :user

  scope :active, -> { where(expires_at: Time.current..) }

  def self.sweep_expired
    where(expires_at: ..Time.current).delete_all
  end
end
