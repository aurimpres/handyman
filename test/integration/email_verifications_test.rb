require "test_helper"

class EmailVerificationsTest < ActionDispatch::IntegrationTest
  def register(email = "fresh@example.com")
    post registration_path, params: { user: {
      email_address: email, password: "password123", password_confirmation: "password123"
    } }
    User.find_by(email_address: email)
  end

  test "registration does NOT sign the user in; it starts pending verification" do
    user = register
    assert_redirected_to email_verification_path
    assert_equal 0, user.auth_sessions.count, "no session should be created at registration"

    follow_redirect!
    assert_response :success # pending identity renders the verify page
    assert_match user.email_address, response.body
  end

  test "verifying by code (pending) requires login afterward and creates no session" do
    user = register
    patch email_verification_path, params: { code: user.reload.email_verification_code }

    assert_redirected_to new_session_path(email: user.email_address)
    assert user.reload.email_verified?
    assert_equal 0, user.auth_sessions.count, "must log in explicitly — no auto-session"
  end

  test "the email link verifies from a logged-out device and routes to login" do
    user = register
    reset! # simulate a different device / logged-out browser (no pending session)

    get verify_by_token_email_verification_path(token: user.reload.email_verification_token)
    assert_redirected_to new_session_path(email: user.email_address)
    assert user.reload.email_verified?
    assert_equal 0, user.auth_sessions.count
  end

  test "an already-signed-in unverified user stays signed in after verifying" do
    user = User.create!(email_address: "loggedin@example.com", password: "password123")
    sign_in_as user
    user.generate_email_verification!

    patch email_verification_path, params: { code: user.reload.email_verification_code }
    assert_redirected_to root_path
    assert user.reload.email_verified?
    assert_operator user.auth_sessions.count, :>=, 1, "session is preserved"
  end

  test "the verify page redirects to login when there is no pending or signed-in user" do
    get email_verification_path
    assert_redirected_to new_session_path
  end

  test "an invalid token routes to login with an alert" do
    get verify_by_token_email_verification_path(token: "nope")
    assert_redirected_to new_session_path
  end
end
