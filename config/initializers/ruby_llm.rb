RubyLLM.configure do |config|
  # Google AI Studio (Gemini) – simple API key, no GCP project needed.
  # Get/regenerate key at: https://aistudio.google.com/app/apikey
  #
  # To list available Gemini model IDs:
  #   rails runner "puts RubyLLM.models.select { |m| m.id.to_s.include?('gemini') }.map(&:id)"
  config.gemini_api_key = ENV.fetch("GOOGLE_API_KEY")
end
