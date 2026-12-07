# Site-update broadcasts to the opted-in user base (notify_updates). Each method
# targets a single user so the broadcast jobs can fan out per recipient.
class SiteUpdateMailer < ApplicationMailer
  def new_guide(user, guide)
    @guide = guide
    @link  = guide_url(guide)
    mail(to: user.email_address, subject: "🔧 Ghid nou pe Cum Dreg: #{guide.title}")
  end

  def announcement(user, subject, body)
    @subject = subject
    @body    = body
    mail(to: user.email_address, subject: subject)
  end
end
