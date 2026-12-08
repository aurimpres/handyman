# A work order ("fișă de lucrare") a logged-in client sends to a chosen specialist.
# `fisa` holds the AI-structured snapshot (titlu, rezumat, piese, timp, risc).
class JobRequest < ApplicationRecord
  belongs_to :specialist_profile
  belongs_to :user
  belongs_to :ai_interaction, optional: true
  has_one_attached :photo

  include ValidatableImage
  validates_image :photo

  validates :problem_text, presence: true, length: { minimum: 5, maximum: 2000 }
  validates :contact_phone, presence: true, length: { maximum: 40 }
  validates :contact_email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true

  scope :recent, -> { order(created_at: :desc) }

  # Convenience accessors over the stored fișă snapshot.
  %w[titlu_scurt rezumat_tehnic timp_estimat_minute nivel_risc].each do |key|
    define_method(key) { fisa[key] }
  end

  def piese_probabile
    Array(fisa["piese_probabile"])
  end
end
