class Review < ApplicationRecord
  include ValidatableImage

  belongs_to :user
  belongs_to :guide
  has_one_attached :finished_photo

  validates :helpful, inclusion: { in: [ true, false ] }
  validates :user_id, uniqueness: { scope: :guide_id }
  validates_image :finished_photo

  after_save    :refresh_guide_feedback
  after_destroy :refresh_guide_feedback

  private

  def refresh_guide_feedback
    guide.recalculate_feedback! unless guide.destroyed?
  end
end
