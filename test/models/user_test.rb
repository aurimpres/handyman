require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "SKIP_TWO_FACTOR bypasses the 2FA requirement (dev convenience)" do
    admin = User.new(admin: true)
    assert admin.two_factor_required?, "admins require 2FA by default"

    ENV["SKIP_TWO_FACTOR"] = "true"
    assert_not admin.two_factor_required?, "SKIP_TWO_FACTOR disables the requirement"
  ensure
    ENV["SKIP_TWO_FACTOR"] = nil
  end

  test "spend_credit! decrements and never goes below zero" do
    user = User.create!(email_address: "credit@example.com", password: "password123", credits: 1)

    assert user.spend_credit!
    assert_equal 0, user.reload.credits

    assert_not user.spend_credit! # already at zero
    assert_equal 0, user.reload.credits
  end

  test "WELCOME_CREDITS is a positive grant for new accounts" do
    assert_operator User::WELCOME_CREDITS, :>, 0
  end
end
