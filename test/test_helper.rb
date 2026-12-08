ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"
require "webmock/minitest"

# Block all real HTTP calls in tests (AI calls must be mocked)
WebMock.disable_net_connect!(allow_localhost: true)

# Disable Profitshare by default so the suite is deterministic even when the
# dev container injects real credentials from .env. Tests that exercise it set
# these in their own setup and stub the HTTP with WebMock.
ENV["PROFITSHARE_API_KEY"]  = nil
ENV["PROFITSHARE_API_USER"] = nil

# Keep two-factor enforced in tests regardless of the dev container's SKIP_TWO_FACTOR.
ENV["SKIP_TWO_FACTOR"] = nil

module ActionDispatch
  class IntegrationTest
    # Logs the given user in through the real session flow, transparently
    # completing any required second factor (admins are forced into TOTP).
    def sign_in_as(user, password: "password123")
      post session_path, params: { email_address: user.email_address, password: password }
      complete_two_factor_for(user) if user.two_factor_required?
      user
    end

    def complete_two_factor_for(user)
      if user.reload.totp_setup_required?
        get two_factor_setup_path # provisions the secret
        post two_factor_setup_path, params: { code: ROTP::TOTP.new(user.reload.otp_secret).now }
      elsif user.totp_enabled?
        post two_factor_challenge_path, params: { code: ROTP::TOTP.new(user.otp_secret).now }
      else # email OTP — read the 6-digit code from the delivered email
        code = ActionMailer::Base.deliveries.last.body.encoded[/\b\d{6}\b/]
        post two_factor_challenge_path, params: { code: code }
      end
    end
  end
end

module ActiveSupport
  class TestCase
    fixtures :all

    # Helper to build a valid AI response hash for mocking
    def mock_ai_response(overrides = {})
      {
        "guide_slug"          => nil,
        "identified"          => "test object",
        "confidence"          => "high",
        "clarifying_question" => nil,
        "answer"              => "Răspuns de test.",
        "warnings"            => [],
        "stop"                => false,
        "stop_reason"         => nil
      }.merge(overrides.stringify_keys)
    end
  end
end
