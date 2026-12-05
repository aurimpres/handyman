puts "Seeding guides..."
load Rails.root.join("db/seeds/guides_generated.rb")

prize = Guide.find_or_create_by!(slug: "inlocuire-priza") do |g|
  g.title              = "Înlocuire priză electrică"
  g.description        = "Înlocuiește o priză uzată sau defectă în câțiva pași simpli, fără electrician."
  g.category           = :electric
  g.difficulty         = :incepator
  g.estimated_time     = 20
  g.requires_power_off = true
end

prize.steps.find_or_create_by!(position: 1) do |s|
  s.title        = "Oprește curentul de la tablou"
  s.instruction  = "Mergi la tabloul electric și dă jos siguranța circuitului respectiv. Verifică cu un tester că priza nu mai are tensiune."
  s.safety_gate  = true
  s.gate_question = "Ai verificat cu testerul că priza nu are curent?"
end

prize.steps.find_or_create_by!(position: 2) do |s|
  s.title        = "Demontează capacul și priza veche"
  s.instruction  = "Deșurubează șurubul central al capacului, scoate capacul și deșurubează priza din doză. Trage ușor priza afară fără să forțezi firele."
  s.safety_gate  = false
end

prize.steps.find_or_create_by!(position: 3) do |s|
  s.title        = "Conectează firele la priza nouă"
  s.instruction  = "Conectează firul de fază (maro/negru) la borna L, nulul (albastru) la borna N și pământul (galben-verde) la borna PE. Strânge bine șuruburile."
  s.safety_gate  = true
  s.gate_question = "Toate cele trei fire sunt bine fixate și nu există fire libere în doză?"
end

prize.steps.find_or_create_by!(position: 4) do |s|
  s.title        = "Montează priza și repune curentul"
  s.instruction  = "Împinge priza cu grijă în doză, fixeaz-o cu șuruburile, pune capacul și redă curentul de la tablou. Testează priza cu un aparat."
  s.safety_gate  = false
end

# Tools & materials for the prize guide (showcases the "Unelte și materiale" UI).
{
  "Șurubelniță cu cap plat" => [ :electrice, 1, true ],
  "Creion de tensiune"      => [ :masurare,  1, true ],
  "Priză nouă"              => [ :electrice, 1, true ],
  "Clește patent"           => [ :electrice, 1, false ]
}.each do |name, (cat, qty, req)|
  tool = Tool.find_or_create_by!(name: name) { |t| t.category = cat }
  prize.guide_tools.find_or_create_by!(tool: tool) { |gt| gt.quantity = qty; gt.required = req }
end

robinet = Guide.find_or_create_by!(slug: "inlocuire-robinet-bucatarie") do |g|
  g.title          = "Înlocuire robinet de bucătărie"
  g.description    = "Schimbă un robinet care picură sau este uzat fără să chemi un instalator."
  g.category       = :instalatii
  g.difficulty     = :incepator
  g.estimated_time = 30
end

robinet.steps.find_or_create_by!(position: 1) do |s|
  s.title        = "Închide apa rece și caldă"
  s.instruction  = "Închide robinetele de închidere de sub chiuvetă (sau, dacă nu există, de la contorul principal). Deschide robinetul vechi pentru a elibera presiunea din conducte."
  s.safety_gate  = true
  s.gate_question = "Ai verificat că nu mai curge apă când deschizi robinetul?"
end

robinet.steps.find_or_create_by!(position: 2) do |s|
  s.title        = "Deconectează furtunurile flexibile"
  s.instruction  = "Cu o cheie franceză, deșurubează furtunurile flexibile de apă caldă și rece de la robinet. Pune un prosop sub chiuvetă pentru apa rămasă în conducte."
  s.safety_gate  = false
end

robinet.steps.find_or_create_by!(position: 3) do |s|
  s.title        = "Scoate robinetul vechi"
  s.instruction  = "Deșurubează piulița de fixare de sub chiuvetă (accesibilă din dulap). Scoate robinetul vechi împreună cu garnitura."
  s.safety_gate  = false
end

robinet.steps.find_or_create_by!(position: 4) do |s|
  s.title        = "Montează robinetul nou"
  s.instruction  = "Introdu robinetul nou prin orificiul chiuvetei, pune garnitura și strânge piulița de fixare. Conectează furtunurile flexibile și strânge bine."
  s.safety_gate  = false
end

robinet.steps.find_or_create_by!(position: 5) do |s|
  s.title        = "Testează etanșeitatea"
  s.instruction  = "Deschide apa de la robinete de închidere și verifică toate îmbinările cu un prosop uscat. Nu trebuie să apară nicio picătură."
  s.safety_gate  = true
  s.gate_question = "Nu există scurgeri la niciuna din îmbinări după 2 minute?"
end

# Tools & materials for the robinet guide.
{
  "Cheie franceză"    => [ :instalatii, 1, true ],
  "Robinet nou"       => [ :instalatii, 1, true ],
  "Bandă de teflon"   => [ :instalatii, 1, true ],
  "Găleată și prosop" => [ :generale,   1, false ]
}.each do |name, (cat, qty, req)|
  tool = Tool.find_or_create_by!(name: name) { |t| t.category = cat }
  robinet.guide_tools.find_or_create_by!(tool: tool) { |gt| gt.quantity = qty; gt.required = req }
end

puts "Applying safety review..."
load Rails.root.join("db/seeds/safety_review.rb")

puts "Done: #{Guide.count} ghiduri, #{Step.count} pași."
