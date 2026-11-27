ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"
require "webmock/minitest"

# Block all real HTTP calls in tests (AI calls must be mocked)
WebMock.disable_net_connect!(allow_localhost: true)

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
