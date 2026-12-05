class GuideRequestMailer < ApplicationMailer
  def published(guide_request)
    @request = guide_request
    @guide   = guide_request.guide
    @link    = @guide ? guide_url(@guide) : root_url
    mail(to: guide_request.user.email_address, subject: "🔧 Ghidul cerut de tine este gata – Cum Dreg")
  end
end
