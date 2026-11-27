class GuideTool < ApplicationRecord
  belongs_to :guide
  belongs_to :tool

  validates :quantity, numericality: { greater_than: 0 }, allow_nil: true
  validates :guide_id, uniqueness: { scope: :tool_id }
end
