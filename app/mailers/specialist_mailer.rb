class SpecialistMailer < ApplicationMailer
  def approved(profile)
    @profile = profile
    @link    = specialist_url(profile)
    mail(to: profile.user.email_address, subject: "🔧 Contul tău de specialist a fost aprobat – Cum Dreg")
  end
end
