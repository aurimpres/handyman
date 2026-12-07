# Updates the current user's email notification preferences (the toggles in the
# "Notificări" card on the account page). Unchecked checkboxes submit "0".
class NotificationSettingsController < ApplicationController
  before_action :require_authentication

  def update
    current_user.update(notification_params)
    redirect_to edit_password_path, notice: "Preferințele de notificare au fost salvate."
  end

  private

  # Permit only the toggles relevant to the user's role (mirrors the account UI).
  # notify_specialist/notify_admin are meaningless — and now un-permitted — for
  # users who aren't a specialist / admin.
  def notification_params
    permitted = %i[notify_maintenance notify_guide_requests notify_updates]
    permitted << :notify_specialist if current_user.specialist_profile.present?
    permitted << :notify_admin      if current_user.admin?
    params.require(:user).permit(*permitted)
  end
end
