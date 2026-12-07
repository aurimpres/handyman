class RecoveryCode < ApplicationRecord
  belongs_to :user

  scope :active, -> { where(consumed_at: nil) }
end
