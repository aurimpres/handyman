class Review < ApplicationRecord
  belongs_to :user
  belongs_to :guide

  validates :rating, presence: true, inclusion: { in: 1..5 }
  validates :user_id, uniqueness: { scope: :guide_id }

  after_save    :refresh_guide_rating
  after_destroy :refresh_guide_rating

  private

  def refresh_guide_rating
    guide.recalculate_rating! unless guide.destroyed?
  end
end
