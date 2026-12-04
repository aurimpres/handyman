module Authentication
  extend ActiveSupport::Concern

  included do
    before_action :resume_session
    helper_method :current_user, :authenticated?, :current_user_admin?
  end

  private

  def authenticated?
    current_user.present?
  end

  def current_user
    Current.user
  end

  def current_user_admin?
    current_user&.admin?
  end

  def resume_session
    Current.auth_session ||= find_session_by_cookie
  end

  def find_session_by_cookie
    AuthSession.find_by(id: cookies.signed[:auth_session_id])
  end

  def require_authentication
    unless authenticated?
      session[:return_to_after_authenticating] = request.url
      redirect_to new_session_path, alert: "Autentifică-te pentru a continua."
    end
  end

  def require_admin
    unless current_user_admin?
      redirect_to root_path, alert: "Acces restricționat."
    end
  end

  def after_authentication_url
    session.delete(:return_to_after_authenticating) || root_url
  end

  def start_new_session_for(user)
    user.auth_sessions.create!(
      user_agent: request.user_agent,
      ip_address: request.remote_ip
    ).tap do |auth_session|
      Current.auth_session = auth_session
      cookies.signed.permanent[:auth_session_id] = {
        value: auth_session.id,
        httponly: true,
        same_site: :lax
      }
    end
  end

  def terminate_session
    Current.auth_session&.destroy
    cookies.delete(:auth_session_id)
  end
end
