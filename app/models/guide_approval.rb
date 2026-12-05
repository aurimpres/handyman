class GuideApproval < ApplicationRecord
  belongs_to :guide
  belongs_to :specialist_profile
  belongs_to :confirmed_by, class_name: "User", optional: true

  validates :specialist_profile_id, uniqueness: { scope: :guide_id }

  # Only admin-confirmed approvals are shown publicly ("Revizuit de specialist").
  scope :confirmed, -> { where(confirmed_by_admin: true) }

  def confirm!(admin)
    update!(confirmed_by_admin: true, confirmed_by: admin, confirmed_at: Time.current)
  end

  def unconfirm!
    update!(confirmed_by_admin: false, confirmed_by: nil, confirmed_at: nil)
  end
end
