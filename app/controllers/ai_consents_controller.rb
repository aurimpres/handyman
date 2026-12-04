class AiConsentsController < ApplicationController
  # Records consent to AI processing: a cookie for everyone (so anonymous users
  # aren't re-asked) plus a timestamp on the account for signed-in users.
  def create
    cookies[:ai_consent] = { value: "1", expires: 1.year.from_now, same_site: :lax }
    current_user&.update(ai_consent_at: Time.current)
    respond_to do |format|
      format.json { head :no_content }
      format.any  { redirect_back_or_to root_path, notice: "Consimțământ salvat." }
    end
  end

  # Revoke (from account settings).
  def destroy
    cookies.delete(:ai_consent)
    current_user&.update(ai_consent_at: nil)
    redirect_back_or_to edit_password_path, notice: "Consimțământ retras."
  end
end
