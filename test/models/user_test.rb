require "test_helper"

class UserTest < ActiveSupport::TestCase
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
