# A work order ("fișă de lucrare") a logged-in client sends to a chosen specialist.
# `fisa` holds the AI-structured snapshot (titlu, rezumat, piese, timp, risc).
class JobRequest < ApplicationRecord
  belongs_to :specialist_profile
  belongs_to :user
  belongs_to :ai_interaction, optional: true
  has_one_attached :photo

  include ValidatableImage
  validates_image :photo

  # Lifecycle of a fișă, from the specialist's point of view.
  STATUSES = %w[sent accepted rejected details_requested].freeze

  # Statuses a specialist may set from the inbox (everything except the initial "sent").
  SPECIALIST_ACTIONS = (STATUSES - %w[sent]).freeze

  validates :problem_text, presence: true, length: { minimum: 5, maximum: 2000 }
  validates :contact_phone, presence: true, length: { maximum: 40 }
  validates :contact_email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
  validates :status, inclusion: { in: STATUSES }

  scope :recent, -> { order(created_at: :desc) }

  # Romanian label + Tailwind chip classes for the current status.
  BADGES = {
    "sent"              => { label: "Nouă",          css: "bg-sky-100 text-sky-700" },
    "accepted"          => { label: "Acceptată",     css: "bg-emerald-100 text-emerald-700" },
    "rejected"          => { label: "Respinsă",      css: "bg-rose-100 text-rose-700" },
    "details_requested" => { label: "Detalii cerute", css: "bg-amber-100 text-amber-700" }
  }.freeze

  def status_badge
    BADGES.fetch(status, BADGES["sent"])
  end

  # Set a specialist-chosen status, stamping when it changed. Returns false for
  # anything not in SPECIALIST_ACTIONS so the controller can reject bad input.
  def apply_status(new_status)
    return false unless SPECIALIST_ACTIONS.include?(new_status)

    update(status: new_status, status_updated_at: Time.current)
  end

  # Convenience accessors over the stored fișă snapshot.
  %w[titlu_scurt rezumat_tehnic timp_estimat_minute nivel_risc].each do |key|
    define_method(key) { fisa[key] }
  end

  def piese_probabile
    Array(fisa["piese_probabile"])
  end
end
