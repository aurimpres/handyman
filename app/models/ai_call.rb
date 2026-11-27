class AiCall < ApplicationRecord
  belongs_to :repair_session, optional: true

  validates :model, presence: true
  validates :duration_ms, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true

  scope :recent, -> { order(created_at: :desc) }
  scope :for_session, ->(session) { where(repair_session: session) }

  def total_tokens
    input_tokens.to_i + output_tokens.to_i
  end
end
