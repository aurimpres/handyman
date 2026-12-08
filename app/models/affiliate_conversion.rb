# A conversion (commission) reported by an affiliate network's server-to-server
# postback. Currently only Profitshare; `network` keeps the door open for others.
class AffiliateConversion < ApplicationRecord
  validates :network, :external_id, presence: true
  validates :external_id, uniqueness: { scope: :network }

  scope :recent, -> { order(created_at: :desc) }

  def self.total_commission
    sum(:commission_amount)
  end
end
