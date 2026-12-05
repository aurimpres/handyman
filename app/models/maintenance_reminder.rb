class MaintenanceReminder < ApplicationRecord
  belongs_to :home_item
  belongs_to :user
  belongs_to :guide, optional: true

  validates :task, presence: true
  validates :interval_months, numericality: { greater_than: 0 }
  validates :next_due_on, presence: true

  scope :active, -> { where(active: true) }
  scope :due,    -> { where(active: true).where("next_due_on <= ?", Date.current) }
  # Due and not emailed about recently (avoid re-nagging within 30 days).
  scope :notifiable, -> {
    due.where("last_notified_on IS NULL OR last_notified_on < ?", 30.days.ago.to_date)
  }

  # User confirmed the task is done: stamp the item and roll the next due date
  # forward by the interval, clearing the notification throttle.
  def mark_done!
    transaction do
      home_item.update!(last_maintenance_on: Date.current)
      update!(next_due_on: Date.current >> interval_months, last_notified_on: nil)
    end
  end

  def snooze!(months: 1)
    update!(next_due_on: next_due_on >> months, last_notified_on: nil)
  end
end
