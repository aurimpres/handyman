class StopCondition < ApplicationRecord
  belongs_to :guide

  validates :description, presence: true
  validates :user_message, presence: true
end
