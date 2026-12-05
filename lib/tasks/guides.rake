# frozen_string_literal: true

GUIDE_TOPICS = [
  # Electric (35)
  { title: "Înlocuire întrerupător simplu", category: "electric", requires_power_off: true },
  { title: "Înlocuire întrerupător dublu", category: "electric", requires_power_off: true },
  { title: "Montare întrerupător dimmer", category: "electric", requires_power_off: true },
  { title: "Înlocuire siguranță fuzibilă la tablou", category: "electric", requires_power_off: true },
  { title: "Resetare disjunctor declanșat", category: "electric", requires_power_off: false },
  { title: "Montare lampă de tavan", category: "electric", requires_power_off: true },
  { title: "Înlocuire bec halogen cu LED", category: "electric", requires_power_off: false },
  { title: "Montare priză USB", category: "electric", requires_power_off: true },
  { title: "Montare senzor de mișcare pentru lumini exterioare", category: "electric", requires_power_off: true },
  { title: "Schimbare ștecher defect", category: "electric", requires_power_off: false },
  { title: "Reparare cablu prelungitor", category: "electric", requires_power_off: false },
  { title: "Montare priză exterior rezistentă la umiditate", category: "electric", requires_power_off: true },
  { title: "Testare prize cu tester de tensiune", category: "electric", requires_power_off: false },
  { title: "Montare timer pe priză", category: "electric", requires_power_off: false },
  { title: "Înlocuire tub fluorescent", category: "electric", requires_power_off: true },
  { title: "Montare aplică de perete", category: "electric", requires_power_off: true },
  { title: "Înlocuire starter neon", category: "electric", requires_power_off: true },
  { title: "Montare ventilator de tavan", category: "electric", requires_power_off: true },
  { title: "Montare termostat programabil", category: "electric", requires_power_off: true },
  { title: "Schimbare baterie detector de fum", category: "electric", requires_power_off: false },
  { title: "Montare detector de monoxid de carbon", category: "electric", requires_power_off: false },
  { title: "Înlocuire cablu de alimentare aspirator", category: "electric", requires_power_off: false },
  { title: "Reparare întrerupător defect", category: "electric", requires_power_off: true },
  { title: "Montare șină proiector LED", category: "electric", requires_power_off: true },
  { title: "Curățare contacte electrice oxidate", category: "electric", requires_power_off: true },
  { title: "Montare timer pentru pompa de acvariu", category: "electric", requires_power_off: false },
  { title: "Înlocuire cordon lampă de birou", category: "electric", requires_power_off: false },
  { title: "Montare senzor crepuscular exterior", category: "electric", requires_power_off: true },
  { title: "Testare continuitate circuit cu multimetru", category: "electric", requires_power_off: false },
  { title: "Montare buton sonerie ușă", category: "electric", requires_power_off: false },
  { title: "Înlocuire priză electrică de pardoseală", category: "electric", requires_power_off: true },
  { title: "Montare baie cu ventilator de extracție", category: "electric", requires_power_off: true },
  { title: "Verificare și strângere borne în tabloul electric", category: "electric", requires_power_off: true },
  { title: "Montare întrerupător cap-scară", category: "electric", requires_power_off: true },
  { title: "Înlocuire priză cu protecție diferențială", category: "electric", requires_power_off: true },

  # Instalatii (35)
  { title: "Înlocuire garnituri robinet", category: "instalatii", requires_power_off: false },
  { title: "Desfundare sifon chiuvetă", category: "instalatii", requires_power_off: false },
  { title: "Montare sifon nou chiuvetă", category: "instalatii", requires_power_off: false },
  { title: "Înlocuire rezervor WC", category: "instalatii", requires_power_off: false },
  { title: "Reparare mecanism de scurgere WC", category: "instalatii", requires_power_off: false },
  { title: "Înlocuire capac WC", category: "instalatii", requires_power_off: false },
  { title: "Desfundare WC cu pompa", category: "instalatii", requires_power_off: false },
  { title: "Înlocuire baterie de baie", category: "instalatii", requires_power_off: false },
  { title: "Reparare baterie de baie care picură", category: "instalatii", requires_power_off: false },
  { title: "Montare filtru de apă sub chiuvetă", category: "instalatii", requires_power_off: false },
  { title: "Înlocuire furtun de duș", category: "instalatii", requires_power_off: false },
  { title: "Reparare duș care picură", category: "instalatii", requires_power_off: false },
  { title: "Purjare calorifer", category: "instalatii", requires_power_off: false },
  { title: "Înlocuire robinet termostat calorifer", category: "instalatii", requires_power_off: false },
  { title: "Montare robinet cu sferă", category: "instalatii", requires_power_off: false },
  { title: "Montare sifon pardoseală", category: "instalatii", requires_power_off: false },
  { title: "Desfundare coloana de scurgere cu spirală", category: "instalatii", requires_power_off: false },
  { title: "Înlocuire anod sacrificial boiler", category: "instalatii", requires_power_off: false },
  { title: "Curățare filtru stație de dedurizare", category: "instalatii", requires_power_off: false },
  { title: "Reparare robinet de grădină", category: "instalatii", requires_power_off: false },
  { title: "Montare reductor de presiune", category: "instalatii", requires_power_off: false },
  { title: "Înlocuire garnitură scurgere cada", category: "instalatii", requires_power_off: false },
  { title: "Înlocuire furtun flexibil sub chiuvetă", category: "instalatii", requires_power_off: false },
  { title: "Montare robinet de colț", category: "instalatii", requires_power_off: false },
  { title: "Reparare picurare baterie monocomandă", category: "instalatii", requires_power_off: false },
  { title: "Schimbare cartuș baterie monocomandă", category: "instalatii", requires_power_off: false },
  { title: "Curățare cap duș înfundat", category: "instalatii", requires_power_off: false },
  { title: "Montare senzor de scurgere apă", category: "instalatii", requires_power_off: false },
  { title: "Înlocuire pompă recirculare boiler", category: "instalatii", requires_power_off: false },
  { title: "Dezinfectare rezervor de apă potabilă", category: "instalatii", requires_power_off: false },
  { title: "Reparare conductă fisurată cu colier de reparație", category: "instalatii", requires_power_off: false },
  { title: "Montare vas de expansiune", category: "instalatii", requires_power_off: false },
  { title: "Înlocuire robinet de siguranță boiler", category: "instalatii", requires_power_off: false },
  { title: "Curățare filtru Y conductă de apă", category: "instalatii", requires_power_off: false },
  { title: "Montare apometru suplimentar branșament", category: "instalatii", requires_power_off: false },

  # Altele (30)
  { title: "Reparare balama ușă care scârțâie", category: "altele", requires_power_off: false },
  { title: "Reglare ușă care nu se închide bine", category: "altele", requires_power_off: false },
  { title: "Înlocuire mâner ușă interior", category: "altele", requires_power_off: false },
  { title: "Montare yală suplimentară", category: "altele", requires_power_off: false },
  { title: "Înlocuire cheie de blocare fereastră PVC", category: "altele", requires_power_off: false },
  { title: "Montare opritor de ușă", category: "altele", requires_power_off: false },
  { title: "Chituire rost cu silicon", category: "altele", requires_power_off: false },
  { title: "Schimbare garnitură fereastră PVC", category: "altele", requires_power_off: false },
  { title: "Montare perdele cu șine de aluminiu", category: "altele", requires_power_off: false },
  { title: "Montare jaluzele orizontale", category: "altele", requires_power_off: false },
  { title: "Montare etajeră pe perete", category: "altele", requires_power_off: false },
  { title: "Montare TV pe perete cu suport articulat", category: "altele", requires_power_off: false },
  { title: "Ancorare dulap în perete de beton", category: "altele", requires_power_off: false },
  { title: "Reparare sertar care nu culisează", category: "altele", requires_power_off: false },
  { title: "Schimbare balamale mobilier", category: "altele", requires_power_off: false },
  { title: "Montare prag de trecere", category: "altele", requires_power_off: false },
  { title: "Reparare parchet care scârțâie", category: "altele", requires_power_off: false },
  { title: "Montare plintă parchet", category: "altele", requires_power_off: false },
  { title: "Chituire rosturi gresie", category: "altele", requires_power_off: false },
  { title: "Reparare gresie crăpată", category: "altele", requires_power_off: false },
  { title: "Curățare rosturi gresie cu bicarbonat", category: "altele", requires_power_off: false },
  { title: "Montare suport hârtie toaletă", category: "altele", requires_power_off: false },
  { title: "Montare oglindă pe perete cu console", category: "altele", requires_power_off: false },
  { title: "Montare suport prosoape pe calorifer", category: "altele", requires_power_off: false },
  { title: "Reparare tencuială crăpată", category: "altele", requires_power_off: false },
  { title: "Vopsire perete interior cu rolă", category: "altele", requires_power_off: false },
  { title: "Aplicare tapet autoadeziv", category: "altele", requires_power_off: false },
  { title: "Reparare tavan fals din gips-carton", category: "altele", requires_power_off: false },
  { title: "Izolare fonică ușă cu profil cauciuc", category: "altele", requires_power_off: false },
  { title: "Montare prag antifonare ușă", category: "altele", requires_power_off: false },
].freeze

GUIDE_GENERATE_SYSTEM_PROMPT = <<~PROMPT.freeze
  Ești un expert în reparații casnice. Generezi ghiduri detaliate în limba română pentru utilizatori non-specializați.
  Răspunde NUMAI cu JSON valid, fără text suplimentar, fără markdown, fără ```json.
  Ghidul trebuie să aibă 4-6 pași practici, clari și concizi.
  Pașii periculoși (contact cu electricitate, apă sub presiune, chimicale) trebuie să aibă safety_gate: true și gate_question completat.

  difficulty reflectă riscul și experiența necesară, NU doar durata:
  - "incepator": unelte simple, fără risc major;
  - "intermediar": ceva experiență sau unelte electrice;
  - "avansat": risc ridicat (electric, presiune) sau precizie mare.

  estimated_time: număr întreg de minute, REALIST pentru un începător. NU plafona durata la 45 de minute.
  Lucrările complexe (montaj ventilator, înlocuire rezervor WC, reparații de gresie) durează realist 60–180 de minute.

  Ton și limbaj:
  - Adresează-te consecvent la persoana a II-a singular ("tu": verifică, scoate, strânge). Nu folosi pluralul de politețe.
  - Folosește terminologia românească uzuală, nu traduceri mecanice din engleză:
    anod de magneziu (nu "anod sacrificial"); siguranță automată (nu "disjunctor"/"breaker");
    ventilator de baie / de extracție (nu "baie cu ventilator"); protecția diferențială (RCD/RCBO) se montează în tabloul electric, nu la fiecare priză.
PROMPT

ROMANIAN_CHARS = {
  "ă" => "a", "Ă" => "A",
  "â" => "a", "Â" => "A",
  "î" => "i", "Î" => "I",
  "ș" => "s", "Ș" => "S", "ş" => "s", "Ş" => "S",
  "ț" => "t", "Ț" => "T", "ţ" => "t", "Ţ" => "T"
}.freeze

def guides_generate_slug(title)
  ascii = title.gsub(Regexp.union(ROMANIAN_CHARS.keys), ROMANIAN_CHARS)
  ascii.parameterize
end

def guides_call_gemini(title, model)
  prompt = <<~PROMPT
    Generează un ghid practic de reparații casnice pentru: "#{title}"

    Returnează JSON cu exact această schemă (fără alte chei):
    {
      "description": "1-2 propoziții ce explică ce face ghidul și de ce ar alege cineva să îl urmeze",
      "difficulty": "incepator" | "intermediar" | "avansat",
      "estimated_time": <minute ca număr întreg, realist>,
      "tools": [
        {
          "name": "nume unealtă sau material",
          "quantity": <număr întreg, implicit 1>,
          "required": true | false,
          "category": "electrice" | "instalatii" | "masurare" | "generale"
        }
      ],
      "steps": [
        {
          "position": <număr întreg>,
          "title": "titlu scurt pas",
          "instruction": "instrucțiune detaliată, minim 2 propoziții",
          "safety_gate": true | false,
          "gate_question": "întrebare de confirmare" | null
        }
      ]
    }

    "tools" listează toate uneltele și materialele necesare, astfel încât utilizatorul să le pregătească ÎNAINTE de primul pas.
    Dacă safety_gate este true, gate_question NU poate fi null.
  PROMPT

  chat = RubyLLM.chat(model: model)
  chat.with_instructions(GUIDE_GENERATE_SYSTEM_PROMPT)
  response = chat.ask(prompt)

  text = response.content.strip.gsub(/\A```(?:json)?\s*|\s*```\z/m, "")
  JSON.parse(text)
end

def guides_persist(topic, json, slug)
  Guide.transaction do
    guide = Guide.create!(
      title:              topic[:title],
      slug:               slug,
      description:        json["description"],
      category:           topic[:category],
      difficulty:         json["difficulty"],
      estimated_time:     json["estimated_time"].to_i,
      requires_power_off: topic[:requires_power_off]
    )

    json["steps"].each do |s|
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

      category = Tool.categories.key?(t["category"]) ? t["category"] : "generale"
      tool = Tool.find_or_create_by!(name: name) { |tt| tt.category = category }
      guide.guide_tools.create!(
        tool:     tool,
        quantity: [ t["quantity"].to_i, 1 ].max,
        required: t.fetch("required", true) != false
      )
    end

    guide
  end
end

GUIDE_TOOLS_SYSTEM_PROMPT = <<~PROMPT.freeze
  Ești un expert în reparații casnice. Pe baza titlului, descrierii și pașilor unui ghid existent,
  deduci lista completă de unelte și materiale necesare.
  Răspunde NUMAI cu JSON valid (un array), fără text suplimentar, fără markdown, fără ```json.
  Folosește denumirile românești uzuale (ex. "siguranță automată", nu "disjunctor"; "anod de magneziu", nu "anod sacrificial").
PROMPT

def guides_backfill_tools(guide, model)
  steps_text = guide.steps.ordered.map { |s| "#{s.position}. #{s.title}: #{s.instruction}" }.join("\n")

  prompt = <<~PROMPT
    Ghid: "#{guide.title}"
    Descriere: #{guide.description}
    Pași:
    #{steps_text}

    Returnează un array JSON cu uneltele și materialele necesare pentru acest ghid (fără alte chei):
    [
      {
        "name": "nume unealtă sau material",
        "quantity": <număr întreg, implicit 1>,
        "required": true | false,
        "category": "electrice" | "instalatii" | "masurare" | "generale"
      }
    ]
  PROMPT

  chat = RubyLLM.chat(model: model)
  chat.with_instructions(GUIDE_TOOLS_SYSTEM_PROMPT)
  response = chat.ask(prompt)

  text = response.content.strip.gsub(/\A```(?:json)?\s*|\s*```\z/m, "")
  tools = JSON.parse(text)

  Guide.transaction do
    Array(tools).each do |t|
      name = t["name"].to_s.strip
      next if name.blank?

      category = Tool.categories.key?(t["category"]) ? t["category"] : "generale"
      tool = Tool.find_or_create_by!(name: name) { |tt| tt.category = category }
      guide.guide_tools.find_or_create_by!(tool: tool) do |gt|
        gt.quantity = [ t["quantity"].to_i, 1 ].max
        gt.required = t.fetch("required", true) != false
      end
    end
  end

  tools.size
end

namespace :guides do
  desc "Generate AI content for all GUIDE_TOPICS and persist to DB (skips existing slugs). " \
       "Set GUIDES_MODEL env var to override model (default: AI_MODEL_FAST or gemini-1.5-flash). " \
       "Set GUIDES_LIMIT=N to generate only the first N topics."
  task generate: :environment do
    model  = ENV.fetch("GUIDES_MODEL", ENV.fetch("AI_MODEL_FAST", "gemini-1.5-flash"))
    limit  = ENV["GUIDES_LIMIT"]&.to_i
    topics = limit ? GUIDE_TOPICS.first(limit) : GUIDE_TOPICS

    puts "Model: #{model} | Topics: #{topics.size}"
    puts ""

    created = 0
    skipped = 0
    failed  = 0

    topics.each_with_index do |topic, idx|
      slug = guides_generate_slug(topic[:title])

      if Guide.exists?(slug: slug)
        print "s"
        skipped += 1
        next
      end

      begin
        json = guides_call_gemini(topic[:title], model)
        guides_persist(topic, json, slug)
        print "."
        created += 1
        sleep 2 unless idx == topics.size - 1
      rescue => e
        puts "\n  [FAIL] #{topic[:title]}: #{e.message}"
        failed += 1
      end
    end

    puts ""
    puts ""
    puts "Done. Created: #{created} | Skipped: #{skipped} | Failed: #{failed}"
    puts "Total guides in DB: #{Guide.count}"
  end

  desc "Dump all GUIDE_TOPICS guides from DB into db/seeds/guides_generated.rb"
  task dump_seed: :environment do
    slugs    = GUIDE_TOPICS.map { |t| guides_generate_slug(t[:title]) }
    guides   = Guide.includes(:steps, guide_tools: :tool).where(slug: slugs).order(:category, :slug)
    out_path = Rails.root.join("db/seeds/guides_generated.rb")

    FileUtils.mkdir_p(out_path.dirname)

    File.open(out_path, "w", encoding: "utf-8") do |f|
      f.puts "# frozen_string_literal: true"
      f.puts "# Auto-generated by rake guides:dump_seed — do not edit by hand."
      f.puts "# #{guides.size} guides | generated #{Time.now.strftime('%Y-%m-%d')}"
      f.puts

      guides.each do |g|
        f.puts "Guide.find_or_create_by!(slug: #{g.slug.inspect}) do |gg|"
        f.puts "  gg.title              = #{g.title.inspect}"
        f.puts "  gg.description        = #{g.description.inspect}"
        f.puts "  gg.category           = #{g.category.to_sym.inspect}"
        f.puts "  gg.difficulty         = #{g.difficulty.to_sym.inspect}"
        f.puts "  gg.estimated_time     = #{g.estimated_time}"
        f.puts "  gg.requires_power_off = #{g.requires_power_off}"
        f.puts "  gg.informational      = #{g.informational}"
        f.puts "end.tap do |gg|"
        g.steps.ordered.each do |s|
          f.puts "  gg.steps.find_or_create_by!(position: #{s.position}) do |ss|"
          f.puts "    ss.title        = #{s.title.inspect}"
          f.puts "    ss.instruction  = #{s.instruction.inspect}"
          f.puts "    ss.safety_gate  = #{s.safety_gate}"
          f.puts "    ss.gate_question = #{s.gate_question.inspect}" if s.safety_gate?
          f.puts "  end"
        end
        g.guide_tools.includes(:tool).sort_by { |gt| gt.tool.name }.each do |gt|
          f.puts "  tool = Tool.find_or_create_by!(name: #{gt.tool.name.inspect}) { |tt| tt.category = #{gt.tool.category.to_sym.inspect} }"
          f.puts "  gg.guide_tools.find_or_create_by!(tool: tool) { |x| x.quantity = #{gt.quantity}; x.required = #{gt.required} }"
        end
        f.puts "end"
        f.puts
      end
    end

    puts "Written #{guides.size} guides → #{out_path}"
    puts "Add to db/seeds.rb:  load Rails.root.join('db/seeds/guides_generated.rb')"
  end

  desc "Preview the slug list without calling the API"
  task preview: :environment do
    GUIDE_TOPICS.each_with_index do |topic, i|
      slug    = guides_generate_slug(topic[:title])
      exists  = Guide.exists?(slug: slug) ? " [EXISTS]" : ""
      puts "#{(i + 1).to_s.rjust(3)}. [#{topic[:category]}] #{slug}#{exists}"
    end
    puts ""
    puts "Total: #{GUIDE_TOPICS.size} topics | Existing: #{Guide.count} guides in DB"
  end

  desc "Derive tools & materials for guides from their existing description + steps via AI. " \
       "Skips guides that already have tools (set FORCE=1 to redo). " \
       "GUIDES_MODEL overrides model; GUIDES_LIMIT=N limits count."
  task backfill_tools: :environment do
    model = ENV.fetch("GUIDES_MODEL", ENV.fetch("AI_MODEL_FAST", "gemini-1.5-flash"))
    scope = ENV["FORCE"] == "1" ? Guide.all : Guide.where.missing(:guide_tools)
    scope = scope.limit(ENV["GUIDES_LIMIT"].to_i) if ENV["GUIDES_LIMIT"]
    guides = scope.to_a

    puts "Model: #{model} | Guides to backfill: #{guides.size}"
    done = 0
    failed = 0

    guides.each_with_index do |guide, idx|
      guide.guide_tools.destroy_all if ENV["FORCE"] == "1"
      count = guides_backfill_tools(guide, model)
      print "."
      $stdout.flush
      done += 1
      sleep 2 unless idx == guides.size - 1
    rescue => e
      puts "\n  [FAIL] #{guide.slug}: #{e.message}"
      failed += 1
    end

    puts ""
    puts "Done. Backfilled: #{done} | Failed: #{failed} | GuideTools total: #{GuideTool.count}"
  end

  desc "Apply safety audit: flag dangerous/illegal guides informational + recalibrate difficulty"
  task safety_review: :environment do
    load Rails.root.join("db/seeds/safety_review.rb")
    puts "Done. Informational guides: #{Guide.where(informational: true).count}"
  end

  desc "Backfill guide embeddings (set FORCE=1 to re-embed every guide)"
  task embed: :environment do
    scope = ENV["FORCE"] == "1" ? Guide.all : Guide.where(embedding: nil)
    total = scope.count
    puts "Embedding #{total} guide(s)..."

    scope.find_each.with_index(1) do |guide, i|
      guide.refresh_embedding!
      print "."
      $stdout.flush
    rescue => e
      warn "\n  ! #{guide.slug}: #{e.class}: #{e.message}"
    end

    puts ""
    puts "Done. #{Guide.where.not(embedding: nil).count}/#{Guide.count} guides have embeddings."
  end
end
