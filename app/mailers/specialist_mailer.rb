class SpecialistMailer < ApplicationMailer
  def approved(profile)
    @profile = profile
    @link    = specialist_url(profile)
    mail(to: profile.user.email_address, subject: "🔧 Contul tău de specialist a fost aprobat – Cum Dreg")
  end

  def rejected(profile)
    @profile = profile
    mail(to: profile.user.email_address, subject: "Cererea ta de specialist – Cum Dreg")
  end

  def suspended(profile)
    @profile = profile
    mail(to: profile.user.email_address, subject: "Profilul tău de specialist a fost suspendat – Cum Dreg")
  end
end
