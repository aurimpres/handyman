class MaintenanceRemindersController < ApplicationController
  before_action :require_authentication
  before_action :set_reminder

  # Single update endpoint driven by ?op=done|snooze|deactivate|activate.
  def update
    case params[:op]
    when "done"       then @reminder.mark_done!
    when "snooze"     then @reminder.snooze!
    when "deactivate" then @reminder.update!(active: false)
    when "activate"   then @reminder.update!(active: true)
    end
    redirect_to home_items_path, notice: notice_for(params[:op])
  end

  def destroy
    @reminder.destroy
    redirect_to home_items_path, notice: "Mementou șters."
  end

  private

  def set_reminder
    @reminder = current_user.maintenance_reminders.find(params[:id])
  end

  def notice_for(op)
    {
      "done"       => "Bravo! Următoarea verificare a fost reprogramată.",
      "snooze"     => "Amânat cu o lună.",
      "deactivate" => "Mementou dezactivat.",
      "activate"   => "Mementou reactivat."
    }.fetch(op, "Actualizat.")
  end
end
