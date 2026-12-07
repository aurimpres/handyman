# Admin-facing alerts. Each method targets a single admin so the caller can fan
# out across admins who opted in (user.notify?("admin")).
class AdminMailer < ApplicationMailer
  def new_specialist_application(profile, admin)
    @profile = profile
    @link    = admin_specialist_url(profile)
    mail(to: admin.email_address, subject: "🔧 Cerere nouă de specialist – Cum Dreg")
  end

  def new_guide_request(request, admin)
    @request = request
    @link    = admin_guide_requests_url
    mail(to: admin.email_address, subject: "📝 Cerere nouă de ghid – Cum Dreg")
  end
end
