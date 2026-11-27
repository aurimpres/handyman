class Step < ApplicationRecord
  belongs_to :guide
  has_one_attached :image

  validates :position, presence: true, numericality: { greater_than: 0 }
  validates :title, presence: true
  validates :instruction, presence: true
  validates :gate_question, presence: true, if: :safety_gate?

  scope :ordered, -> { order(:position) }

  def requires_confirmation?
    safety_gate?
  end
end
