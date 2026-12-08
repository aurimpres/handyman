class SpecialistProfile < ApplicationRecord
  include ValidatableImage

  # Diacritics → ASCII for slugs (Rails' default transliterate misses ș/ț).
  SLUG_TRANSLITERATION = {
    "ă" => "a", "â" => "a", "î" => "i", "ș" => "s", "ş" => "s", "ț" => "t", "ţ" => "t"
  }.freeze
  MAX_CREDENTIALS = 8

  belongs_to :user
  belongs_to :approved_by, class_name: "User", optional: true

  has_many :guide_approvals, dependent: :destroy
  has_many :guides, through: :guide_approvals
  has_many :job_requests, dependent: :destroy
  has_many_attached :credentials

  # Verification docs are user-uploaded (anyone can apply), so bound the type,
  # size, and count. Images or PDFs only.
  validates_attachments :credentials, limit: MAX_CREDENTIALS

  enum :status, { pending: 0, approved: 1, rejected: 2, suspended: 3 }

  # Optional specialization, aligned with Guide categories.
  CATEGORIES = Guide.categories.keys.freeze

  # Declared authorization type (trust signal shown once approved).
  CREDENTIAL_TYPES = %w[PFA SRL ANRE ISCIR Altele].freeze

  # Coarse location ("zona ta") — județele României + sectoarele Bucureștiului.
  COUNTIES = ([ "București" ] + %w[
    Alba Arad Argeș Bacău Bihor Bistrița-Năsăud Botoșani Brașov Brăila Buzău
    Caraș-Severin Călărași Cluj Constanța Covasna Dâmbovița Dolj Galați Giurgiu
    Gorj Harghita Hunedoara Ialomița Iași Ilfov Maramureș Mehedinți Mureș Neamț
    Olt Prahova Satu-Mare Sălaj Sibiu Suceava Teleorman Timiș Tulcea Vaslui Vâlcea Vrancea
  ]).freeze

  before_validation :set_slug, on: :create

  validates :user_id, uniqueness: true
  validates :display_name, presence: true, length: { maximum: 120 }
  validates :slug, presence: true, uniqueness: true, format: { with: /\A[a-z0-9-]+\z/ }
  validates :category, inclusion: { in: CATEGORIES }, allow_blank: true
  validates :credential_type, inclusion: { in: CREDENTIAL_TYPES }, allow_blank: true
  validates :county, inclusion: { in: COUNTIES }, allow_blank: true
  validates :website, format: { with: %r{\Ahttps?://.+\z}i }, allow_blank: true
  validates :description, length: { maximum: 2000 }

  scope :approved,  -> { where(status: :approved) }
  scope :featured,  -> { where(featured: true) }
  scope :by_category, ->(cat) { where(category: cat) }
  scope :by_county,   ->(c)   { where(county: c) }
  scope :accepting_leads, -> { approved.where(accepts_leads: true) }
  # Featured first, then most-reviewed-guides, then newest.
  scope :listed, -> { approved.order(featured: :desc, created_at: :desc) }

  def to_param
    slug
  end

  # Publicly visible only once approved.
  def public?
    approved?
  end

  # Can receive a job request (fișă) by email right now.
  def available_for_leads?
    approved? && accepts_leads?
  end

  # Guides this specialist has had admin-confirmed.
  def confirmed_guides
    guides.merge(GuideApproval.confirmed)
  end

  def approve!(admin)
    update!(status: :approved, approved_at: Time.current, approved_by: admin)
  end

  private

  def set_slug
    return if slug.present? || display_name.blank?

    base = display_name.downcase.gsub(Regexp.union(SLUG_TRANSLITERATION.keys), SLUG_TRANSLITERATION).parameterize
    base = "specialist" if base.blank?
    candidate = base
    suffix = 1
    candidate = "#{base}-#{suffix += 1}" while SpecialistProfile.exists?(slug: candidate)
    self.slug = candidate
  end
end
