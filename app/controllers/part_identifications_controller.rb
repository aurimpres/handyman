class PartIdentificationsController < ApplicationController
  before_action :check_photo_credit

  def create
    unless PartIdentifier.configured?
      render json: { error: "Serviciul de identificare nu este configurat." },
             status: :service_unavailable and return
    end

    unless params[:image].present?
      render json: { error: "Te rog încarcă o fotografie." },
             status: :unprocessable_entity and return
    end

    unless valid_image_upload?(params[:image])
      render json: { error: "Fotografie invalidă (JPG, PNG sau WebP, max 10 MB)." },
             status: :unprocessable_entity and return
    end

    result = PartIdentifier.new.identify(params[:image], caption: params[:caption])
    consume_photo_credit
    render json: result
  rescue PartIdentifier::ApiError => e
    render json: { error: e.message }, status: :unprocessable_entity
  rescue PartIdentifier::UnconfiguredError
    render json: { error: "Serviciul nu este disponibil momentan." },
           status: :service_unavailable
  rescue StandardError => e
    Rails.logger.error "PartIdentifier error: #{e.class}: #{e.message}"
    render json: { error: "Eroare internă. Încearcă din nou." },
           status: :internal_server_error
  end
end
