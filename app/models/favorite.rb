class Favorite < ApplicationRecord
  belongs_to :user
  belongs_to :guide

  validates :user_id, uniqueness: { scope: :guide_id }
end
