# Updates the current user's email notification preferences (the toggles in the
# "Notificări" card on the account page). Unchecked checkboxes submit "0".
class NotificationSettingsController < ApplicationController
  before_action :require_authentication

  def update
    current_user.update(notification_params)
    redirect_to edit_password_path, notice: "Preferințele de notificare au fost salvate."
  end

  private

  def notification_params
    params.require(:user).permit(
      :notify_maintenance, :notify_guide_requests, :notify_specialist, :notify_admin
    )
  end
end
