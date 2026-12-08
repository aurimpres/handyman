# Generates and persists a Guide (steps + tools) from a title via the LLM.
# Used by the admin "generate from request" flow; mirrors the prompt in
# lib/tasks/guides.rake (which does bulk seeding).
class GuideGenerator
  class Error < StandardError; end

  TRANSLIT = {
    "ă" => "a", "â" => "a", "î" => "i", "ș" => "s", "ş" => "s", "ț" => "t", "ţ" => "t"
  }.freeze

  SYSTEM_PROMPT = <<~PROMPT.freeze
    Ești un expert în reparații casnice. Generezi ghiduri detaliate în limba română pentru utilizatori non-specializați.
    Răspunde NUMAI cu JSON valid, fără text suplimentar, fără markdown, fără ```json.
    Ghidul trebuie să aibă 4-6 pași practici, clari și concizi.
    Pașii periculoși (electricitate, apă sub presiune, chimicale) trebuie să aibă safety_gate: true și gate_question completat.
    estimated_time: minute realiste pentru un începător (nu plafona la 45 min).
    Adresează-te la persoana a II-a singular ("tu"). Folosește terminologia românească uzuală.
  PROMPT

  def self.call(...) = new(...).call

  def initialize(title:, category:, requires_power_off: false, model: nil)
    @title = title.to_s.strip
    @category = category
    @requires_power_off = requires_power_off
    @model = model || ENV.fetch("AI_MODEL_FAST", "gemini-1.5-flash")
  end

  def call
    raise Error, "Titlu gol" if @title.blank?

    slug = generate_slug(@title)
    raise Error, "Există deja un ghid cu acest slug" if Guide.exists?(slug: slug)

    json = request_json
    persist(json, slug)
  end

  private

  def generate_slug(title)
    title.downcase.gsub(Regexp.union(TRANSLIT.keys), TRANSLIT).parameterize
  end

  def request_json
    prompt = <<~PROMPT
      Generează un ghid practic de reparații casnice pentru: "#{@title}"
      Returnează JSON cu exact această schemă (fără alte chei):
      {
        "description": "1-2 propoziții",
        "recommended_product": "produsul principal pe care utilizatorul l-ar cumpăra pentru această lucrare, 2-5 cuvinte potrivite pentru căutare într-un magazin online (ex: 'lămpi solare de grădină', 'trimmer electric gazon', 'kit irigații prin picurare'). null dacă nu există un produs principal.",
        "difficulty": "incepator" | "intermediar" | "avansat",
        "estimated_time": <minute întreg, realist>,
        "tools": [ { "name": "...", "quantity": <int>, "required": true|false, "category": "electrice"|"instalatii"|"masurare"|"generale" } ],
        "steps": [ { "position": <int>, "title": "...", "instruction": "min 2 propoziții", "safety_gate": true|false, "gate_question": "..."|null } ]
      }
    PROMPT

    chat = RubyLLM.chat(model: @model)
    chat.with_instructions(SYSTEM_PROMPT)
    response = chat.ask(prompt)
    text = response.content.strip.gsub(/\A```(?:json)?\s*|\s*```\z/m, "")
    JSON.parse(text)
  rescue JSON::ParserError => e
    raise Error, "Răspuns AI invalid: #{e.message}"
  end

  def persist(json, slug)
    Guide.transaction do
      guide = Guide.create!(
        title:               @title,
        slug:                slug,
        description:         json["description"],
        category:            @category,
        difficulty:          Guide.difficulties.key?(json["difficulty"]) ? json["difficulty"] : "incepator",
        estimated_time:      [ json["estimated_time"].to_i, 1 ].max,
        requires_power_off:  @requires_power_off,
        recommended_product: json["recommended_product"].presence
      )

      Array(json["steps"]).each do |s|
        guide.steps.create!(
          position:      s["position"].to_i,
          title:         s["title"],
          instruction:   s["instruction"],
          safety_gate:   s["safety_gate"] == true,
          gate_question: s["safety_gate"] == true ? s["gate_question"] : nil
        )
      end

      Array(json["tools"]).each do |t|
        name = t["name"].to_s.strip
        next if name.blank?

        cat = Tool.categories.key?(t["category"]) ? t["category"] : "generale"
        tool = Tool.find_or_create_by!(name: name) { |tt| tt.category = cat }
        guide.guide_tools.create!(tool: tool, quantity: [ t["quantity"].to_i, 1 ].max,
                                  required: t.fetch("required", true) != false)
      end

      # One curated affiliate link per guide: the main product (eMAG search via
      # Profitshare), filled in the background. Tools stay link-free by default.
      GuideRecommendedProductJob.perform_later(guide.id) if guide.recommended_product.present? && Profitshare.configured?

      guide
    end
  end
end
