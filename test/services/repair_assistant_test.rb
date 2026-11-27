require "test_helper"

class RepairAssistantTest < ActiveSupport::TestCase
  setup do
    @assistant = RepairAssistant.new
  end

  test "ask raises NotImplementedError before Stage 4" do
    assert_raises(NotImplementedError) { @assistant.ask("test") }
  end

  test "identify_guide raises NotImplementedError before Stage 4" do
    assert_raises(NotImplementedError) { @assistant.identify_guide("baterie chiuveta") }
  end

  test "embed raises NotImplementedError before Stage 5" do
    assert_raises(NotImplementedError) { @assistant.embed("test") }
  end

  test "RESPONSE_SCHEMA contains required fields" do
    required = RepairAssistant::RESPONSE_SCHEMA["required"]
    %w[identified confidence answer warnings stop].each do |field|
      assert_includes required, field
    end
  end

  test "validate_response! accepts valid response" do
    assistant = RepairAssistant.new
    valid = {
      "guide_slug"          => nil,
      "identified"          => "priză Schuko",
      "confidence"          => "high",
      "clarifying_question" => nil,
      "answer"              => "Da, puteți continua.",
      "warnings"            => [],
      "stop"                => false,
      "stop_reason"         => nil
    }
    # private method – test via send
    assert_equal valid, assistant.send(:validate_response!, valid)
  end

  test "validate_response! raises on invalid confidence value" do
    assistant = RepairAssistant.new
    invalid = mock_ai_response("confidence" => "maybe")
    assert_raises(RepairAssistant::InvalidResponseError) do
      assistant.send(:validate_response!, invalid)
    end
  end

  test "validate_response! raises on missing required field" do
    assistant = RepairAssistant.new
    invalid = mock_ai_response.except("answer")
    assert_raises(RepairAssistant::InvalidResponseError) do
      assistant.send(:validate_response!, invalid)
    end
  end
end
