require "test_helper"

class MaintenanceReminderTest < ActiveSupport::TestCase
  setup do
    @user = User.create!(email_address: "mr@example.com", password: "password123")
    @item = @user.home_items.create!(name: "Centrală", category: "centrala")
    @reminder = @item.maintenance_reminders.first
  end

  test "mark_done! stamps the item and rolls the due date forward" do
    @reminder.update!(next_due_on: Date.current, last_notified_on: Date.current)
    @reminder.mark_done!
    assert_equal Date.current, @item.reload.last_maintenance_on
    assert_equal (Date.current >> 12), @reminder.reload.next_due_on
    assert_nil @reminder.last_notified_on
  end

  test "due scope finds only active, past-due reminders" do
    @reminder.update!(next_due_on: Date.current - 1)
    assert_includes MaintenanceReminder.due, @reminder

    @reminder.update!(active: false)
    assert_not_includes MaintenanceReminder.due, @reminder
  end

  test "notifiable excludes reminders emailed within 30 days" do
    @reminder.update!(next_due_on: Date.current - 1, last_notified_on: Date.current - 5)
    assert_not_includes MaintenanceReminder.notifiable, @reminder

    @reminder.update!(last_notified_on: Date.current - 40)
    assert_includes MaintenanceReminder.notifiable, @reminder
  end
end
