class JobRequestMailer < ApplicationMailer
  def to_specialist(job_request)
    @job_request = job_request
    @specialist  = job_request.specialist_profile
    @fisa        = job_request.fisa
    mail(to: @specialist.user.email_address, subject: "📩 Cerere nouă de lucrare – Cum Dreg")
  end

  def confirmation(job_request)
    @job_request = job_request
    @specialist  = job_request.specialist_profile
    mail(to: job_request.contact_email,
         subject: "Cererea ta a fost trimisă către #{@specialist.display_name} – Cum Dreg")
  end
end
