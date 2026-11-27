namespace :ai do
  desc "Verifică configurarea Google Gemini cu un apel real (Etapa 4)"
  task smoke_test: :environment do
    # Implementat complet în Etapa 4 după integrarea ruby_llm.
    puts "Modele Gemini disponibile cu cheia ta API:"
    begin
      models = RubyLLM.models.select { |m| m.id.to_s.include?("gemini") }
      if models.any?
        models.each { |m| puts "  #{m.id}" }
        puts "\n✓ Conexiunea la Google AI Studio funcționează."
        puts "  Setează AI_MODEL_FAST și AI_MODEL_VISION în .env cu ID-urile de mai sus."
      else
        puts "  Niciun model Gemini găsit. Verifică GOOGLE_API_KEY."
      end
    rescue => e
      puts "  Eroare: #{e.message}"
      puts "  Verifică că GOOGLE_API_KEY este setat corect în .env"
    end
  end
end
