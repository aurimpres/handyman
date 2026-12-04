require "test_helper"

class PasswordResetTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.create!(email_address: "reset@example.com", password: "password123")
  end

  # Regression: the reset flow broke on the Rails 8.1 upgrade — has_secure_password
  # now owns `password_reset_token`, routes were keyed by :id, and the collection
  # helper was referenced in the singular. These exercise the flow end to end.

  test "requesting a reset emails the user and redirects to the code page" do
    assert_emails 1 do
      post password_resets_path, params: { email_address: @user.email_address }
    end
    assert_response :redirect
    assert_match %r{/password_resets/check}, @response.redirect_url
  end

  test "the reset email links to an edit URL with a token" do
    post password_resets_path, params: { email_address: @user.email_address }
    mail = ActionMailer::Base.deliveries.last
    assert_match %r{/password_resets/[^/"]+/edit}, mail.body.encoded
  end

  test "link path: the email token lets the user set a new password and signs in" do
    post password_resets_path, params: { email_address: @user.email_address }
    token = @user.password_reset_token
    get edit_password_reset_path(token: token)
    assert_response :success
    patch password_reset_path(token: token),
          params: { password: "brandnew123", password_confirmation: "brandnew123" }
    assert_redirected_to root_path
    assert @user.reload.authenticate("brandnew123"), "password should be updated"
  end

  test "code path: the 6-digit code advances to the edit page" do
    post password_resets_path, params: { email_address: @user.email_address }
    token = @user.password_reset_token
    code  = @user.reload.password_reset_code
    post verify_code_password_resets_path, params: { token: token, code: code }
    assert_response :redirect
    assert_match %r{/password_resets/[^/]+/edit}, @response.redirect_url
  end

  test "a wrong code re-renders with an error" do
    post password_resets_path, params: { email_address: @user.email_address }
    post verify_code_password_resets_path,
         params: { token: @user.password_reset_token, code: "000000" }
    assert_response :unprocessable_entity
  end

  test "an invalid token on edit redirects to new" do
    get edit_password_reset_path(token: "garbage")
    assert_redirected_to new_password_reset_path
  end

  test "an unknown email still redirects to check without sending an email" do
    assert_no_emails do
      post password_resets_path, params: { email_address: "nobody@example.com" }
    end
    assert_response :redirect
    assert_match %r{/password_resets/check}, @response.redirect_url
  end
end
