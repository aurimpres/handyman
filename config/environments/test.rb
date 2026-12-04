require "active_support/core_ext/integer/time"

Rails.application.configure do
  config.enable_reloading = false
  config.eager_load = ENV["CI"].present?
  config.public_file_server.headers = { "Cache-Control" => "public, max-age=3600" }
  config.consider_all_requests_local = true

  config.cache_store = :null_store
  config.action_dispatch.show_exceptions = :rescuable
  config.action_mailer.perform_caching = false
  # Capture emails in ActionMailer::Base.deliveries instead of sending (Rails default).
  config.action_mailer.delivery_method = :test

  config.active_storage.service = :test

  # Disable request forgery protection in test (Rails default).
  config.action_controller.allow_forgery_protection = false

  config.active_support.deprecation = :stderr
  config.active_support.disallowed_deprecation = :raise
  config.active_support.disallowed_deprecation_warnings = []

  config.active_record.migration_error = :page_load
  config.active_record.maintain_test_schema = true
end
