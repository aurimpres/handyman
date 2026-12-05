class RepairAssistant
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

  SYSTEM_PROMPT = <<~PROMPT.freeze
    Ești un asistent tehnic pentru reparații casnice. Ajuți utilizatorii pas cu pas.
    Răspunde NUMAI cu JSON valid, fără text suplimentar, fără markdown, fără ```json.
    Schema obligatorie:
    {
      "guide_slug": null,
      "identified": "descriere scurtă a situației din imagine sau întrebare",
      "confidence": "low|medium|high",
      "clarifying_question": null,
      "answer": "îndrumare clară și concisă în română",
      "warnings": [],
      "stop": false,
      "stop_reason": null
    }
    Setează "stop": true și completează "stop_reason" dacă situația e periculoasă.
    Setează "confidence": "low" dacă imaginea e neclară sau lipsește context.
  PROMPT

  def initialize(session = nil)
    @session = session
  end

  def ask(question, photo_blob: nil, step: nil)
    model = photo_blob ? model_vision : model_fast
    t0    = Process.clock_gettime(Process::CLOCK_MONOTONIC)

    chat = RubyLLM.chat(model: model)
    chat.with_instructions(build_system_prompt(step))

    response = if photo_blob
      chat.ask(question.presence || "Analizează această fotografie și oferă îndrumare.",
               with: photo_blob)
    else
      chat.ask(question)
    end

    ms     = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - t0) * 1000).round
    result = parse_json!(response.content)
    validate_response!(result)

    tokens = response.tokens
    log_call(
      model:        model,
      input_tokens: tokens&.input.to_i,
      output_tokens: tokens&.output.to_i,
      duration_ms:  ms,
      call_type:    photo_blob ? "vision" : "ask",
      prompt:       question.presence,
      response:     result
    )

    result
  end

  # Embeds text with Gemini and returns a 768-dim vector matching the
  # guides.embedding column. Reduced-dimension output is fine for cosine.
  EMBEDDING_DIMENSIONS = 768

  def embed(text)
    RubyLLM.embed(
      text.to_s,
      model:      model_embedding,
      provider:   :gemini,
      dimensions: EMBEDDING_DIMENSIONS
    ).vectors
  end

  private

  def build_system_prompt(step)
    parts = [ SYSTEM_PROMPT ]

    if @session
      g = @session.guide
      parts << "Ghid: #{g.title} | Categorie: #{g.category} | Dificultate: #{g.difficulty}"
    end

    if step
      parts << "Pasul #{step.position}: #{step.title}"
      parts << "Instrucțiune: #{step.instruction}"
      parts << "Întrebare de verificare: #{step.gate_question}" if step.safety_gate?
    end

    parts.join("\n")
  end

  def parse_json!(text)
    cleaned = text.strip.gsub(/\A```(?:json)?\s*|\s*```\z/, "")
    JSON.parse(cleaned)
  rescue JSON::ParserError => e
    raise InvalidResponseError, "Rispuns AI invalid (JSON): #{e.message}"
  end

  def model_fast
    ENV.fetch("AI_MODEL_FAST", "gemini-1.5-flash")
  end

  def model_vision
    ENV.fetch("AI_MODEL_VISION", "gemini-1.5-pro")
  end

  def model_embedding
    ENV.fetch("AI_MODEL_EMBEDDING", "gemini-embedding-001")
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
    schema["properties"]&.each do |key, prop|
      next unless value.key?(key)
      v = value[key]
      allowed = Array(prop["type"])
      ok = allowed.any? do |t|
        case t
        when "string"  then v.is_a?(String)
        when "boolean" then v == true || v == false
        when "array"   then v.is_a?(Array)
        when "null"    then v.nil?
        end
      end
      errors << "#{key}: unexpected type #{v.class}" unless ok
      errors << "#{key}: #{v.inspect} not in #{prop['enum'].inspect}" if prop["enum"] && !prop["enum"].include?(v)
    end
    errors
  end

  def log_call(model:, input_tokens:, output_tokens:, duration_ms:, call_type:, response: nil, prompt: nil)
    cost = estimate_cost_cents(model: model, input: input_tokens, output: output_tokens)
    AiCall.create!(
      repair_session:       @session,
      model:                model,
      input_tokens:         input_tokens,
      output_tokens:        output_tokens,
      duration_ms:          duration_ms,
      estimated_cost_cents: cost,
      call_type:            call_type,
      prompt:               prompt,
      response:             response
    )
  end

  def estimate_cost_cents(model:, input:, output:)
    input_rate  = 0.075  / 1_000_000
    output_rate = 0.30   / 1_000_000
    ((input.to_f * input_rate + output.to_f * output_rate) * 100).round
  end

  class InvalidResponseError < StandardError; end
end
