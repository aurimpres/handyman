class MaintenanceMailer < ApplicationMailer
  def due(user, reminders)
    @user      = user
    @reminders = reminders
    @link      = home_items_url
    mail(to: user.email_address, subject: "🔧 Ai lucrări de mentenanță scadente – Cum Dreg")
  end
end
