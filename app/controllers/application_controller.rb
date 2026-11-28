class ApplicationController < ActionController::Base
  include Authentication

  allow_browser versions: :modern

  before_action :set_session_token

  FREE_ANALYSES_LIMIT = 3

  private

  def set_session_token
    session[:token] ||= SecureRandom.urlsafe_base64(24)
  end

  def current_session_token
    session[:token]
  end

  def check_photo_credit
    if current_user
      unless current_user.credits.positive?
        respond_to do |format|
          format.json { render json: { error: "Nu mai ai credite.", upgrade: true, upgrade_url: new_checkout_path }, status: :payment_required }
          format.html { redirect_to new_checkout_path, alert: "Nu mai ai credite. Cumpără un pachet pentru a continua." }
          format.turbo_stream { redirect_to new_checkout_path, alert: "Nu mai ai credite." }
        end
      end
    else
      used = session[:free_analyses_used].to_i
      if used >= FREE_ANALYSES_LIMIT
        respond_to do |format|
          format.json { render json: { error: "Ai epuizat cele #{FREE_ANALYSES_LIMIT} analize gratuite.", upgrade: true, upgrade_url: new_registration_path }, status: :payment_required }
          format.html { redirect_to new_registration_path, alert: "Creează un cont pentru mai multe analize." }
          format.turbo_stream { redirect_to new_registration_path, alert: "Creează un cont." }
        end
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
