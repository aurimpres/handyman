require "test_helper"

class HomeItemsTest < ActionDispatch::IntegrationTest
  setup do
    @user  = User.create!(email_address: "casa@example.com", password: "password123")
    @other = User.create!(email_address: "alt@example.com", password: "password123")
  end

  test "requires authentication" do
    get home_items_path
    assert_redirected_to new_session_path
  end

  test "creating an item auto-seeds reminders and lists it" do
    sign_in_as @user
    assert_difference -> { HomeItem.count } => 1, -> { MaintenanceReminder.count } => 1 do
      post home_items_path, params: { home_item: { name: "Centrală", category: "centrala" } }
    end
    assert_redirected_to home_items_path
    follow_redirect!
    assert_match "Centrală", response.body
  end

  test "marking a reminder done rolls the next due date forward" do
    sign_in_as @user
    item = @user.home_items.create!(name: "Filtru", category: "filtru")
    r = item.maintenance_reminders.first
    r.update!(next_due_on: Date.current)
    patch maintenance_reminder_path(r, op: "done")
    assert_equal (Date.current >> r.interval_months), r.reload.next_due_on
    assert_equal Date.current, item.reload.last_maintenance_on
  end

  test "cannot touch another user's reminder" do
    item = @other.home_items.create!(name: "X", category: "centrala")
    r = item.maintenance_reminders.first
    sign_in_as @user
    patch maintenance_reminder_path(r, op: "done")
    assert_response :not_found
    assert_nil item.reload.last_maintenance_on
  end

  test "destroying an item removes its reminders" do
    sign_in_as @user
    item = @user.home_items.create!(name: "Mașină", category: "electrocasnic")
    assert_difference -> { MaintenanceReminder.count } => -1 do
      delete home_item_path(item)
    end
  end
end
