class SessionPhoto < ApplicationRecord
  belongs_to :repair_session
  belongs_to :step, optional: true

  has_one_attached :image

  after_create :schedule_purge

  validates :image, presence: true

  scope :expired, -> { where(purge_at: ..Time.current) }

  private

  def schedule_purge
    update_column(:purge_at, 7.days.from_now)
  end
end
