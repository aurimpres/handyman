class ApplicationController < ActionController::Base
  include Authentication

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
      current_user.decrement!(:credits)
    else
      session[:free_analyses_used] = session[:free_analyses_used].to_i + 1
    end
  end
end
