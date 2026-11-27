# Single service object for all AI interactions.
# The rest of the app never imports RubyLLM or references a provider directly.
# To switch providers later, change only this file and config/initializers/ruby_llm.rb.
class RepairAssistant
  # Schema for every AI response – validated before use.
  RESPONSE_SCHEMA = {
    "type" => "object",
    "required" => %w[identified confidence answer warnings stop],
    "additionalProperties" => false,
    "properties" => {
      "guide_slug"          => { "type" => %w[string null] },
      "identified"          => { "type" => "string" },
      "confidence"          => { "type" => "string", "enum" => %w[low medium high] },
      "clarifying_question" => { "type" => %w[string null] },
      "answer"              => { "type" => "string" },
      "warnings"            => { "type" => "array", "items" => { "type" => "string" } },
      "stop"                => { "type" => "boolean" },
      "stop_reason"         => { "type" => %w[string null] }
    }
  }.freeze

  MAX_RETRIES = 1

  def initialize(session = nil)
    @session = session
  end

  # Main entry point – implemented in Stage 4.
  def ask(question, photo_blob: nil, step: nil)
    raise NotImplementedError, "AI integration added in Etapa 4"
  end

  # Identify best guide from free-text description – implemented in Stage 4.
  def identify_guide(description, photo_blob: nil)
    raise NotImplementedError, "AI integration added in Etapa 4"
  end

  # Generate embedding vector for a text – implemented in Stage 5.
  def embed(text)
    raise NotImplementedError, "Semantic search added in Etapa 5"
  end

  private

  def model_fast
    ENV.fetch("AI_MODEL_FAST", "gemini-1.5-flash")
  end

  def model_vision
    ENV.fetch("AI_MODEL_VISION", "gemini-1.5-pro")
  end

  def validate_response!(hash)
    errors = validate_against_schema(hash, RESPONSE_SCHEMA)
    raise InvalidResponseError, errors.join(", ") if errors.any?
    hash
  end

  def validate_against_schema(value, schema)
    errors = []
    if schema["required"]
      (schema["required"] - value.keys).each { |k| errors << "missing key: #{k}" }
    end
    if schema["properties"]
      schema["properties"].each do |key, prop|
        next unless value.key?(key)
        v = value[key]
        allowed_types = Array(prop["type"])
        type_ok = allowed_types.any? do |t|
          case t
          when "string"  then v.is_a?(String)
          when "boolean" then v == true || v == false
          when "array"   then v.is_a?(Array)
          when "null"    then v.nil?
          end
        end
        errors << "#{key}: unexpected type #{v.class}" unless type_ok
        if prop["enum"] && !prop["enum"].include?(v)
          errors << "#{key}: #{v.inspect} not in #{prop['enum'].inspect}"
        end
      end
    end
    errors
  end

  def log_call(model:, input_tokens:, output_tokens:, duration_ms:, call_type:)
    cost = estimate_cost_cents(model: model, input: input_tokens, output: output_tokens)
    AiCall.create!(
      repair_session:       @session,
      model:                model,
      input_tokens:         input_tokens,
      output_tokens:        output_tokens,
      duration_ms:          duration_ms,
      estimated_cost_cents: cost,
      call_type:            call_type
    )
  end

  def estimate_cost_cents(model:, input:, output:)
    # Approximate Vertex AI pricing – update when you know exact SKUs.
    # gemini-1.5-flash: ~$0.075/1M input, ~$0.30/1M output tokens
    input_rate  = 0.075 / 1_000_000
    output_rate = 0.30  / 1_000_000
    ((input.to_f * input_rate + output.to_f * output_rate) * 100).round
  end

  class InvalidResponseError < StandardError; end
end
