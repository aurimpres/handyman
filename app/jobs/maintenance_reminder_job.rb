# Daily (via config/recurring.yml): emails users whose maintenance tasks are due
# and not already nagged about in the last 30 days. Does NOT advance next_due_on
# — that only moves when the user marks the task done.
class MaintenanceReminderJob < ApplicationJob
  queue_as :default

  def perform
    # A job has no request, so Current.host is nil → the mailer would fall back to
    # mailcatcher + localhost links. Pin production so emails go via the real
    # provider and links point at cumdreg.ro.
    Current.host = Current::PRODUCTION_HOSTS.first

    MaintenanceReminder.notifiable.includes(:user, :home_item, :guide)
                       .group_by(&:user).each do |user, reminders|
      # Opted-out users are skipped entirely (not marked notified), so re-enabling
      # the preference lets a still-due reminder reach them next run.
      next unless user.notify?("maintenance")

      MaintenanceMailer.due(user, reminders).deliver_now
      MaintenanceReminder.where(id: reminders.map(&:id)).update_all(last_notified_on: Date.current)
    end
  end
end
