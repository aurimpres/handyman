class Review < ApplicationRecord
  belongs_to :user
  belongs_to :guide
  has_one_attached :finished_photo

  validates :helpful, inclusion: { in: [ true, false ] }
  validates :user_id, uniqueness: { scope: :guide_id }
  validate  :acceptable_finished_photo

  after_save    :refresh_guide_feedback
  after_destroy :refresh_guide_feedback

  private

  def refresh_guide_feedback
    guide.recalculate_feedback! unless guide.destroyed?
  end

  def acceptable_finished_photo
    return unless finished_photo.attached?

    unless finished_photo.content_type.in?(%w[image/png image/jpeg image/jpg image/webp])
      errors.add(:finished_photo, "trebuie să fie o imagine (JPG, PNG sau WebP)")
    end
    if finished_photo.byte_size > 10.megabytes
      errors.add(:finished_photo, "este prea mare (max 10 MB)")
    end
  end
end
