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
    # Registration must not sign the user in — they confirm email, then log in.
    assert_equal 0, user.auth_sessions.count
    assert_redirected_to email_verification_path
  end
end
