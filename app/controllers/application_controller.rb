class ApplicationController < ActionController::Base
  include Authentication
  include TwoFactor

  allow_browser versions: :modern

  before_action :set_session_token
  before_action :set_current_host


  private

  def set_session_token
    session[:token] ||= SecureRandom.urlsafe_base64(24)
  end

  def set_current_host
    Current.host = request.host
  end

  def ai_consented?
    cookies[:ai_consent].present? || current_user&.ai_consented?
  end
  helper_method :ai_consented?

  def current_session_token
    session[:token]
  end

  def check_photo_credit
    if current_user
      unless current_user.credits.positive?
        upgrade_to new_checkout_path, "Nu mai ai credite."
      end
    else
      if session[:free_analyses_used].to_i >= FREE_ANALYSES_LIMIT
        upgrade_to new_registration_path, "Ai epuizat cele #{FREE_ANALYSES_LIMIT} analize gratuite."
      end
    end
  end

  def upgrade_to(url, message)
    respond_to do |format|
      format.json do
        render json: { error: message, upgrade: true, upgrade_url: url }, status: :payment_required
      end
      format.any do
        # Called via fetch (Stimulus) — header signals the JS where to navigate
        response.set_header("X-Upgrade-Url", url)
        head :payment_required
      end
    end
  end

  def consume_photo_credit
    if current_user
      current_user.spend_credit!
    else
      session[:free_analyses_used] = session[:free_analyses_used].to_i + 1
    end
  end

  ALLOWED_IMAGE_TYPES = %w[image/png image/jpeg image/jpg image/webp].freeze
  MAX_UPLOAD_BYTES = 10.megabytes

  # True for a non-empty uploaded image within the allowed types and size. Lets
  # controllers reject junk/oversized uploads before spending credits or calling AI.
  def valid_image_upload?(file)
    file.respond_to?(:content_type) && file.content_type.to_s.in?(ALLOWED_IMAGE_TYPES) &&
      file.respond_to?(:size) && file.size.to_i.positive? && file.size <= MAX_UPLOAD_BYTES
  end
end
