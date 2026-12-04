class Guide < ApplicationRecord
  has_neighbors :embedding

  has_one_attached :image

  has_many :steps, -> { order(:position) }, dependent: :destroy
  accepts_nested_attributes_for :steps, allow_destroy: true, reject_if: :all_blank
  has_many :guide_tools, dependent: :destroy
  has_many :tools, through: :guide_tools
  has_many :stop_conditions, dependent: :destroy
  has_many :repair_sessions, dependent: :destroy
  has_many :reviews, dependent: :destroy
  has_many :favorites, dependent: :destroy

  enum :category, { electric: "electric", instalatii: "instalatii", altele: "altele" }
  enum :difficulty, { incepator: 0, intermediar: 1, avansat: 2 }

  validates :title, presence: true
  validates :slug, presence: true, uniqueness: true, format: { with: /\A[a-z0-9-]+\z/ }
  validates :category, presence: true
  validates :difficulty, presence: true
  validates :estimated_time, numericality: { greater_than: 0 }

  scope :by_category, ->(cat) { where(category: cat) }
  scope :best_rated, -> { order(average_rating: :desc, reviews_count: :desc, title: :asc) }

  after_save_commit :schedule_embedding, if: :embedding_stale?

  # Recomputes the cached rating aggregates from the guide's reviews.
  def recalculate_rating!
    update_columns(
      reviews_count:  reviews.count,
      average_rating: reviews.average(:rating)&.round(2) || 0.0
    )
  end

  def to_param
    slug
  end

  def self.find_by_slug!(slug)
    find_by!(slug: slug)
  end

  # Nearest guides to a query vector by cosine distance. When max_distance is
  # given, only matches at least that close are returned (empty = no good match).
  def self.search_by_embedding(vector, limit: 1, max_distance: nil)
    results = where.not(embedding: nil)
                .nearest_neighbors(:embedding, vector, distance: "cosine")
                .first(limit)
    results = results.select { |g| g.neighbor_distance <= max_distance } if max_distance
    results
  end

  # Text the embedding is computed from.
  def embedding_source
    [ title, description ].compact_blank.join(". ")
  end

  # Recomputes and stores the embedding synchronously.
  def refresh_embedding!
    update_column(:embedding, RepairAssistant.new.embed(embedding_source))
  end

  private

  def embedding_stale?
    saved_change_to_title? || saved_change_to_description? || embedding.nil?
  end

  def schedule_embedding
    EmbedGuideJob.perform_later(id)
  end
end
