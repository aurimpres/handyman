require "test_helper"

class MaintenanceReminderJobTest < ActiveSupport::TestCase
  setup do
    ActionMailer::Base.deliveries.clear
    @user = User.create!(email_address: "job@example.com", password: "password123")
    @item = @user.home_items.create!(name: "Centrală", category: "centrala")
    @reminder = @item.maintenance_reminders.first
  end

  test "emails due reminders, stamps last_notified_on, and throttles re-sends" do
    @reminder.update!(next_due_on: Date.current - 1, last_notified_on: nil)

    MaintenanceReminderJob.perform_now
    assert_equal 1, ActionMailer::Base.deliveries.size
    assert_equal Date.current, @reminder.reload.last_notified_on

    # Running again the same day must not re-notify.
    MaintenanceReminderJob.perform_now
    assert_equal 1, ActionMailer::Base.deliveries.size
  end

  test "skips users who opted out of maintenance notifications" do
    @user.update!(notify_maintenance: false)
    @reminder.update!(next_due_on: Date.current - 1, last_notified_on: nil)

    MaintenanceReminderJob.perform_now
    assert_equal 0, ActionMailer::Base.deliveries.size
    assert_nil @reminder.reload.last_notified_on, "opted-out users are not marked notified"
  end

  test "does not email reminders that are not yet due" do
    @reminder.update!(next_due_on: Date.current + 10, last_notified_on: nil)
    MaintenanceReminderJob.perform_now
    assert_equal 0, ActionMailer::Base.deliveries.size
  end

  test "re-notifies once more than 30 days have passed" do
    @reminder.update!(next_due_on: Date.current - 1, last_notified_on: Date.current - 40)
    MaintenanceReminderJob.perform_now
    assert_equal 1, ActionMailer::Base.deliveries.size
  end
end
