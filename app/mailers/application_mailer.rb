class ApplicationMailer < ActionMailer::Base
  # cumdreg.ro (production) sends via the real SMTP provider from a cumdreg.ro
  # address; everything else (handyman.aurim-dev.space = staging, local) keeps
  # the default SMTP (mailcatcher). See config/environments/production.rb.
  default from: -> { production_mail? ? ENV.fetch("PROD_MAIL_FROM", "Cum Dreg <noreply@cumdreg.ro>")
                                       : "Cum Dreg <noreply@handyman.aurim-dev.space>" }
  layout "mailer"

  def mail(headers = {}, &block)
    headers[:delivery_method_options] = prod_smtp_options if production_mail?
    super
  end

  # Make email links use the right domain per environment.
  def default_url_options
    super.merge(host: production_mail? ? "cumdreg.ro" : ENV.fetch("APP_HOST", "handyman.aurim-dev.space"))
  end

  private

  # Use the real SMTP provider whenever one is configured (only the production
  # server sets PROD_SMTP_ADDRESS); otherwise fall back to mailcatcher. This must
  # NOT depend on Current.host: most mail is sent with `deliver_later`, which runs
  # in a background job with no request, so Current.host would be nil there and
  # every email would silently go to mailcatcher instead of the recipient.
  def production_mail?
    ENV["PROD_SMTP_ADDRESS"].present?
  end

  def prod_smtp_options
    {
      address:              ENV["PROD_SMTP_ADDRESS"],
      port:                 ENV.fetch("PROD_SMTP_PORT", 587).to_i,
      user_name:            ENV["PROD_SMTP_USERNAME"],
      password:             ENV["PROD_SMTP_PASSWORD"],
      authentication:       :plain,
      enable_starttls_auto: true,
      domain:               ENV.fetch("PROD_SMTP_DOMAIN", "cumdreg.ro")
    }
  end
end
