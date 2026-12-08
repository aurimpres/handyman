# Turns a client's problem (text + the earlier AI answer) into a structured
# "fișă de lucrare" for the specialist. Uses Gemini via RubyLLM; falls back to a
# plain fișă if the AI is unconfigured or errors, so the send flow never fails.
class WorkOrderComposer
  RISK_LEVELS = %w[SCAZUT MEDIU RIDICAT].freeze

  SYSTEM_PROMPT = <<~PROMPT.freeze
    Ești asistent tehnic pentru o platformă de reparații casnice din România.
    Pe baza problemei descrise de client, generează o „fișă de lucrare" scurtă pentru
    meșterul care va prelua lucrarea. Răspunde NUMAI cu JSON valid, fără markdown,
    exact în această structură:
    {
      "titlu_scurt": "maxim 8 cuvinte",
      "rezumat_tehnic": "2 propoziții, tehnic, pentru meșter",
      "piese_probabile": ["piesă 1", "piesă 2"],
      "timp_estimat_minute": 30,
      "categorie": "Electric | Instalatii | Centrale | Lacatuserie | Tamplarie | Altele",
      "nivel_risc": "SCAZUT | MEDIU | RIDICAT"
    }
    nivel_risc = RIDICAT pentru tablouri electrice, fire sub tensiune, gaze, centrale
    termice sau țevi principale sub presiune.
  PROMPT

  def self.call(problem_text:, answer_text: nil, category: nil)
    new(problem_text: problem_text, answer_text: answer_text, category: category).call
  end

  def initialize(problem_text:, answer_text: nil, category: nil)
    @problem_text = problem_text.to_s
    @answer_text  = answer_text.to_s
    @category     = category.presence
  end

  def call
    compose_with_ai || fallback
  rescue StandardError => e
    Rails.logger.warn "WorkOrderComposer failed: #{e.class}: #{e.message}"
    fallback
  end

  private

  def compose_with_ai
    return nil if ENV["GOOGLE_API_KEY"].blank?

    chat = RubyLLM.chat(model: ENV.fetch("AI_MODEL_FAST", "gemini-1.5-flash"))
    chat.with_instructions(SYSTEM_PROMPT)
    response = chat.ask(user_prompt)
    data = JSON.parse(response.content.to_s.strip.gsub(/\A```(?:json)?\s*|\s*```\z/, ""))
    normalize(data)
  end

  def normalize(data)
    risc = data["nivel_risc"].to_s.upcase
    {
      "titlu_scurt"         => data["titlu_scurt"].to_s.strip.presence || default_title,
      "rezumat_tehnic"      => data["rezumat_tehnic"].to_s.strip.presence || @problem_text,
      "piese_probabile"     => Array(data["piese_probabile"]).map { |p| p.to_s.strip }.reject(&:blank?).first(10),
      "timp_estimat_minute" => data["timp_estimat_minute"].to_i,
      "categorie"           => data["categorie"].to_s.strip.presence || @category,
      "nivel_risc"          => RISK_LEVELS.include?(risc) ? risc : "MEDIU"
    }
  end

  def fallback
    {
      "titlu_scurt"         => default_title,
      "rezumat_tehnic"      => @problem_text.presence || "—",
      "piese_probabile"     => [],
      "timp_estimat_minute" => 0,
      "categorie"           => @category,
      "nivel_risc"          => "MEDIU"
    }
  end

  def default_title
    @problem_text.truncate(60).presence || "Solicitare reparație"
  end

  def user_prompt
    [
      "Problema clientului: #{@problem_text}",
      ("Răspuns AI anterior: #{@answer_text}" if @answer_text.present?),
      "Generează fișa de lucrare JSON."
    ].compact.join("\n\n")
  end
end
