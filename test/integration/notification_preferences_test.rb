require "test_helper"

class NotificationPreferencesTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  setup do
    # The app runs Solid Queue; swap in the ActiveJob test adapter so we can make
    # enqueued-email assertions, then restore it so other suites are unaffected.
    @original_adapter = ActiveJob::Base.queue_adapter
    ActiveJob::Base.queue_adapter = :test

    @user  = User.create!(email_address: "np_user@ex.com",  password: "password123", email_verified_at: Time.current)
    @admin = User.create!(email_address: "np_admin@ex.com", password: "password123", admin: true)
  end

  teardown { ActiveJob::Base.queue_adapter = @original_adapter }

  # ── Preference updates ──
  test "a user updates their notification preferences" do
    sign_in_as @user
    patch notification_settings_path, params: { user: { notify_maintenance: "0", notify_guide_requests: "1" } }
    @user.reload
    assert_not @user.notify_maintenance, "unchecked box turns the pref off"
    assert @user.notify_guide_requests
    assert_redirected_to edit_password_path
  end

  test "updating preferences requires authentication" do
    patch notification_settings_path, params: { user: { notify_maintenance: "0" } }
    assert_redirected_to new_session_path
  end

  # ── Specialist activity gating ──
  test "approval emails the specialist when opted in" do
    profile = @user.create_specialist_profile!(display_name: "Spec", status: :pending)
    sign_in_as @admin
    assert_enqueued_email_with SpecialistMailer, :approved, args: [ profile ] do
      patch approve_admin_specialist_path(profile)
    end
  end

  test "reject/suspend send no email when the specialist opted out" do
    @user.update!(notify_specialist: false)
    profile = @user.create_specialist_profile!(display_name: "Spec", status: :pending)
    sign_in_as @admin
    assert_no_enqueued_emails do
      patch reject_admin_specialist_path(profile)
      patch suspend_admin_specialist_path(profile)
    end
  end

  test "reject emails the specialist when opted in" do
    profile = @user.create_specialist_profile!(display_name: "Spec", status: :pending)
    sign_in_as @admin
    assert_enqueued_email_with SpecialistMailer, :rejected, args: [ profile ] do
      patch reject_admin_specialist_path(profile)
    end
  end

  # ── Admin fan-out ──
  test "a new self-service application emails only opted-in admins" do
    User.create!(email_address: "np_admin_off@ex.com", password: "password123", admin: true, notify_admin: false)
    sign_in_as @user
    assert_enqueued_emails 1 do # only @admin (opted in); the second admin is opted out
      post specialist_application_path, params: { specialist_profile: { display_name: "New Spec" } }
    end
  end

  test "a new guide request emails opted-in admins" do
    sign_in_as @user
    assert_enqueued_emails 1 do
      post guide_requests_path, params: { guide_request: { query_text: "cum montez un robinet" } }
    end
  end

  # ── Guide request published gating ──
  test "published email respects the requester preference" do
    req   = @user.guide_requests.create!(query_text: "cum montez un robinet")
    guide = Guide.create!(title: "G", slug: "g-#{SecureRandom.hex(3)}", category: "altele",
                          difficulty: "incepator", estimated_time: 5)
    sign_in_as @admin

    @user.update!(notify_guide_requests: false)
    stubbing(GuideGenerator, :call, guide) do
      assert_no_enqueued_emails do
        post generate_admin_guide_request_path(req), params: { title: "G", category: "altele" }
      end
    end
  end

  private

  # Minimal stand-in for Minitest::Mock#stub (not loadable on this minitest build):
  # swap a class method for the duration of the block, then restore it.
  def stubbing(klass, method, return_value)
    original = klass.method(method)
    klass.define_singleton_method(method) { |*, **| return_value }
    yield
  ensure
    klass.define_singleton_method(method, original)
  end
end
