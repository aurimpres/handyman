class Guide < ApplicationRecord
  has_neighbors :embedding

  has_many :steps, -> { order(:position) }, dependent: :destroy
  has_many :guide_tools, dependent: :destroy
  has_many :tools, through: :guide_tools
  has_many :stop_conditions, dependent: :destroy
  has_many :repair_sessions, dependent: :destroy

  enum :category, { electric: "electric", instalatii: "instalatii", altele: "altele" }
  enum :difficulty, { incepator: 0, intermediar: 1, avansat: 2 }

  validates :title, presence: true
  validates :slug, presence: true, uniqueness: true, format: { with: /\A[a-z0-9-]+\z/ }
  validates :category, presence: true
  validates :difficulty, presence: true
  validates :estimated_time, numericality: { greater_than: 0 }

  scope :by_category, ->(cat) { where(category: cat) }

  def to_param
    slug
  end

  def self.find_by_slug!(slug)
    find_by!(slug: slug)
  end
end
