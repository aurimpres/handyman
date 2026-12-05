class EmailVerificationsController < ApplicationController
  before_action :require_authentication
  rate_limit to: 10, within: 5.minutes, only: :update,
             with: -> { redirect_to email_verification_path, alert: "Prea multe încercări. Așteaptă câteva minute." }
  rate_limit to: 3, within: 5.minutes, only: :resend,
             with: -> { redirect_to email_verification_path, alert: "Ai cerut deja un cod. Așteaptă câteva minute." }

  def show
  end

  def update
    if current_user.verify_email_by_code!(params[:code])
      redirect_to root_path, notice: "Email verificat! Bun venit."
    else
      flash.now[:alert] = "Cod incorect. Încearcă din nou."
      render :show, status: :unprocessable_entity
    end
  end

  def verify_by_token
    if current_user.verify_email_by_token!(params[:token])
      redirect_to root_path, notice: "Email verificat! Bun venit."
    else
      redirect_to email_verification_path, alert: "Link invalid sau expirat."
    end
  end

  def resend
    current_user.generate_email_verification!
    redirect_to email_verification_path, notice: "Un nou cod a fost trimis."
  end
end
