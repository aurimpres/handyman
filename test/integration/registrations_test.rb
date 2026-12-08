require "test_helper"

class RegistrationsTest < ActionDispatch::IntegrationTest
  test "a new account is granted the welcome credits" do
    assert_difference -> { User.count }, 1 do
      post registration_path, params: {
        user: {
          email_address: "newbie@example.com",
          password: "password123",
          password_confirmation: "password123"
        }
      }
    end

    user = User.find_by(email_address: "newbie@example.com")
    assert_equal User::WELCOME_CREDITS, user.credits
  end
end
