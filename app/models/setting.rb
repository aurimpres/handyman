class Setting < ApplicationRecord
  validates :key, presence: true, uniqueness: true

  # Known settings and their fallback values. Admins override via the panel.
  DEFAULTS = {
    "dislike_threshold" => "5"
  }.freeze

  # Returns the stored value, else the given default, else the known default.
  def self.fetch(key, default = nil)
    record = find_by(key: key.to_s)
    return record.value if record&.value.present?
    default.nil? ? DEFAULTS[key.to_s] : default
  end

  def self.set(key, value)
    find_or_initialize_by(key: key.to_s).update!(value: value.to_s)
  end

  # Dislike count at which a shared Q&A is auto-hidden (consumed by PR B).
  def self.dislike_threshold
    fetch("dislike_threshold").to_i
  end
end
