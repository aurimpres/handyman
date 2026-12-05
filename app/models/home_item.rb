class HomeItem < ApplicationRecord
  belongs_to :user
  has_many :maintenance_reminders, dependent: :destroy

  enum :category, { centrala: "centrala", electrocasnic: "electrocasnic",
                    vopsea: "vopsea", filtru: "filtru", altele: "altele" }

  validates :name, presence: true, length: { maximum: 120 }
  validates :category, presence: true

  after_create :create_default_reminders

  # Default maintenance tasks per category → auto-created (and editable) when an
  # item is added. task + recurrence; optionally linked to a guide by slug.
  MAINTENANCE_RULES = {
    "centrala"      => [ { task: "Detartrare și verificare centrală termică", interval_months: 12 } ],
    "electrocasnic" => [ { task: "Curățare și întreținere generală", interval_months: 6 } ],
    "filtru"        => [ { task: "Curățare / înlocuire filtru", interval_months: 3 } ]
  }.freeze

  private

  # Seed the suggested reminders for this item's category. `next_due_on` is based
  # on the install/maintenance date when known, otherwise the interval from today.
  def create_default_reminders
    rules = MAINTENANCE_RULES[category]
    return if rules.blank?

    base = last_maintenance_on || installed_on || Date.current
    rules.each do |rule|
      guide = rule[:guide_slug] && Guide.find_by(slug: rule[:guide_slug])
      maintenance_reminders.create!(
        user:            user,
        task:            rule[:task],
        interval_months: rule[:interval_months],
        next_due_on:     base >> rule[:interval_months],
        guide:           guide
      )
    end
  end
end
