class GuideRequest < ApplicationRecord
  belongs_to :user
  belongs_to :guide, optional: true

  enum :status, { pending: "pending", approved: "approved", published: "published", rejected: "rejected" }

  validates :query_text, presence: true, length: { minimum: 5, maximum: 500 }

  scope :recent, -> { order(created_at: :desc) }
end
