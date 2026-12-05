require "active_support/core_ext/integer/time"

Rails.application.configure do
  config.enable_reloading = false
  config.eager_load = true
  config.consider_all_requests_local = false
  config.public_file_server.enabled = ENV["RAILS_SERVE_STATIC_FILES"].present?

  config.assume_ssl = true
  config.force_ssl  = false

  # Only serve the known hosts (blocks Host-header injection). /up is excluded so
  # infra health checks hitting the container by IP still work.
  config.hosts = %w[cumdreg.ro www.cumdreg.ro handyman.aurim-dev.space]
  config.host_authorization = { exclude: ->(request) { request.path == "/up" } }

  config.log_level  = :info
  config.log_tags   = [:request_id]

  config.i18n.fallbacks = true

  config.active_storage.service = :local

  config.cache_store  = :solid_cache_store
  config.active_job.queue_adapter = :solid_queue

  config.action_mailer.perform_caching = false
  config.action_mailer.raise_delivery_errors = false
  config.action_mailer.delivery_method = :smtp
  config.action_mailer.smtp_settings = {
    address: ENV.fetch("SMTP_ADDRESS", "localhost"),
    port:    ENV.fetch("SMTP_PORT", 25).to_i
  }
  config.action_mailer.default_url_options = { host: ENV.fetch("APP_HOST", "handyman.aurim-dev.space") }

  config.action_cable.url            = ENV["ACTION_CABLE_URL"]
  config.action_cable.allowed_request_origins = [ENV["APP_HOST"]]

  config.active_support.report_deprecations = false

  config.log_formatter = ::Logger::Formatter.new

  if ENV["RAILS_LOG_TO_STDOUT"].present?
    logger           = ActiveSupport::Logger.new($stdout)
    logger.formatter = config.log_formatter
    config.logger    = ActiveSupport::TaggedLogging.new(logger)
  end
end
