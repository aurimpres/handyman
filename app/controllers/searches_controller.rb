class SearchesController < ApplicationController
  rate_limit to: 20, within: 1.minute, only: :create,
             with: -> { render json: { error: "Prea multe cereri. Așteaptă un moment." }, status: :too_many_requests }

  # Only photo searches cost a credit; text questions are free.
  before_action :check_photo_credit, if: -> { params[:image].present? }

  # Cosine-distance cutoff for suggesting a guide. Tunable; lower = stricter.
  # Probed: relevant queries land ~0.20–0.36, off-topic ones ~0.42+.
  MAX_DISTANCE = (ENV["GUIDE_MATCH_MAX_DISTANCE"] || "0.40").to_f

  def create
    query = params[:query].to_s.strip
    image = params[:image]

    if query.blank? && image.blank?
      return render json: { error: "Scrie o întrebare sau adaugă o fotografie." },
                    status: :unprocessable_entity
    end

    if image.present? && !valid_image_upload?(image)
      return render json: { error: "Fotografie invalidă (JPG, PNG sau WebP, max 10 MB)." },
                    status: :unprocessable_entity
    end

    unless PartIdentifier.configured?
      return render json: { error: "Serviciul AI nu este configurat." },
                    status: :service_unavailable
    end

    if AiBudget.exceeded?
      return render json: { error: "Serviciul AI e foarte solicitat acum. Încearcă mai târziu." },
                    status: :service_unavailable
    end

    ai = fetch_ai_answer(query, image)
    AiBudget.record_call if ai

    # Match a guide from the user's own words when available, else the AI's text.
    guide = match_guide(query.presence || ai&.dig("message"))

    # Only a total failure — no answer AND no guide — is an error.
    if ai.nil? && guide.nil?
      return render json: { error: "Serviciul AI e momentan indisponibil. Încearcă din nou." },
                    status: :service_unavailable
    end

    status = ai&.dig("status") || "unclear"
    saved  = record_interaction(query, image, status, ai&.dig("message"), guide)

    render json: {
      status:  status,
      message: ai&.dig("message"),
      guide:   guide && guide_payload(guide),
      saved:   saved
    }
  rescue PartIdentifier::UnconfiguredError
    render json: { error: "Serviciul nu este disponibil momentan." }, status: :service_unavailable
  rescue StandardError => e
    Rails.logger.error "Search error: #{e.class}: #{e.message}"
    render json: { error: "Eroare internă. Încearcă din nou." }, status: :internal_server_error
  end

  private

  # Saves the interaction to the signed-in user's private history. Anonymous
  # users get no history (the UI prompts them to register). Never breaks the
  # search — a failed save just means no history entry. Returns true if stored.
  def record_interaction(query, image, status, message, guide)
    return false unless current_user

    current_user.ai_interactions.create!(
      kind:             image.present? ? "photo" : "text",
      query_text:       query.presence,
      answer_text:      message,
      status:           status,
      matched_guide_id: guide&.id
    )
    true
  rescue StandardError => e
    Rails.logger.warn "AiInteraction save failed: #{e.class}: #{e.message}"
    false
  end

  # Returns { "status", "message" } or nil if the AI call fails — a guide match
  # can still carry the result on its own.
  def fetch_ai_answer(query, image)
    client = PartIdentifier.new
    if image.present?
      result = client.identify(image, caption: query.presence)
      consume_photo_credit
      result
    else
      client.ask_text(query)
    end
  rescue PartIdentifier::ApiError, Net::OpenTimeout, Net::ReadTimeout,
         SocketError, Errno::ECONNREFUSED, IOError => e
    Rails.logger.warn "AI answer failed: #{e.class}: #{e.message}"
    nil
  end

  # A failed match must never break the search — the AI answer still stands.
  def match_guide(text)
    return nil if text.blank?

    vector = RepairAssistant.new.embed(text)
    Guide.search_by_embedding(vector, limit: 1, max_distance: MAX_DISTANCE).first
  rescue StandardError => e
    Rails.logger.warn "Guide match failed: #{e.class}: #{e.message}"
    nil
  end

  def guide_payload(guide)
    {
      title:          guide.title,
      category:       guide.category,
      difficulty:     guide.difficulty,
      estimated_time: guide.estimated_time,
      steps_count:    guide.steps.count,
      url:            guide_path(guide)
    }
  end
end
