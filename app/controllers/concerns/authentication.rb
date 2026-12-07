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

  # Gate actions that only an approved specialist may perform.
  def require_specialist
    unless current_user&.specialist?
      redirect_to root_path, alert: "Doar specialiștii aprobați pot face asta."
    end
  end

  # Gate sensitive actions (e.g. buying credits) behind a verified email.
  def require_email_verified
    return if current_user&.email_verified?

    redirect_to email_verification_path, alert: "Verifică-ți adresa de email pentru a continua."
  end

  def after_authentication_url
    session.delete(:return_to_after_authenticating) || root_url
  end

  # Non-auth guest continuity carried across the session rotation at login:
  # the return target, the browser's session token, owned anonymous repair
  # sessions, and the free-analysis counter. None of these grant privileges.
  PRESERVED_SESSION_KEYS = %w[
    return_to_after_authenticating token repair_session_tokens
    free_analyses_used save_repair_session_id
  ].freeze

  def start_new_session_for(user)
    # Rotate the session on privilege elevation (guest/pending → authenticated)
    # to defeat session fixation, keeping only non-auth continuity data.
    preserved = session.to_hash.slice(*PRESERVED_SESSION_KEYS)
    reset_session
    preserved.each { |k, v| session[k] = v }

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
