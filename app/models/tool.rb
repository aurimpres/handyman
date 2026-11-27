class Tool < ApplicationRecord
  has_many :guide_tools, dependent: :destroy
  has_many :guides, through: :guide_tools

  enum :category, {
    electrice: "electrice",
    instalatii: "instalatii",
    masurare: "masurare",
    generale: "generale"
  }

  validates :name, presence: true, uniqueness: true
  validates :category, presence: true
end
