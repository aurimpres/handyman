require "test_helper"

class HomeItemTest < ActiveSupport::TestCase
  setup do
    @user = User.create!(email_address: "home@example.com", password: "password123")
  end

  test "creating a centrala auto-generates its default reminder" do
    item = @user.home_items.create!(name: "Centrală Vaillant", category: "centrala")
    assert_equal 1, item.maintenance_reminders.count
    r = item.maintenance_reminders.first
    assert_equal 12, r.interval_months
    assert_equal @user, r.user
    assert r.next_due_on.present?
  end

  test "categories without rules get no reminders" do
    item = @user.home_items.create!(name: "Vopsea living", category: "vopsea")
    assert_equal 0, item.maintenance_reminders.count
  end

  test "next_due_on is based on last_maintenance_on when present" do
    item = @user.home_items.create!(name: "Filtru apă", category: "filtru",
                                    last_maintenance_on: Date.new(2026, 1, 1))
    assert_equal Date.new(2026, 4, 1), item.maintenance_reminders.first.next_due_on # +3 months
  end

  test "destroying an item destroys its reminders" do
    item = @user.home_items.create!(name: "Mașină spălat", category: "electrocasnic")
    assert_difference -> { MaintenanceReminder.count } => -1 do
      item.destroy
    end
  end
end
