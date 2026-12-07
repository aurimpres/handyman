class UserMailer < ApplicationMailer
  def email_verification(user)
    @user  = user
    @code  = user.email_verification_code
    @link  = verify_by_token_email_verification_url(token: user.email_verification_token)
    mail(to: user.email_address, subject: "🔧 Verifică adresa de email – Cum Dreg")
  end

  def password_reset(user)
    @user  = user
    @code  = user.password_reset_code
    @link  = edit_password_reset_url(token: user.password_reset_token)
    mail(to: user.email_address, subject: "🔧 Resetare parolă – Cum Dreg")
  end

  def login_code(user, code)
    @user = user
    @code = code
    mail(to: user.email_address, subject: "🔧 Codul tău de autentificare – Cum Dreg")
  end
end
