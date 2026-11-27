class ApplicationController < ActionController::Base
  # Allow browser access only (no curl/API abuse)
  allow_browser versions: :modern

  before_action :set_session_token

  private

  def set_session_token
    session[:token] ||= SecureRandom.urlsafe_base64(24)
  end

  def current_session_token
    session[:token]
  end
end
