require "test_helper"

class CheckoutsTest < ActionDispatch::IntegrationTest
  test "unverified user is redirected to email verification" do
    user = User.create!(email_address: "unv@example.com", password: "password123", credits: 0)
    sign_in_as user
    get new_checkout_path
    assert_redirected_to email_verification_path
  end

  test "verified user can open the checkout" do
    user = User.create!(email_address: "ver@example.com", password: "password123",
                        credits: 0, email_verified_at: Time.current)
    sign_in_as user
    get new_checkout_path
    assert_response :success
  end
end
