require_relative "boot"

require "rails"
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
require "active_storage/engine"
require "action_controller/railtie"
require "action_mailer/railtie"
require "action_view/railtie"
require "action_cable/engine"
require "rails/test_unit/railtie"

Bundler.require(*Rails.groups)

module Handyman
  class Application < Rails::Application
    config.load_defaults 8.0

    config.i18n.default_locale = :ro
    config.i18n.available_locales = [:ro]
    config.time_zone = "Europe/Bucharest"

    # Solid backends
    config.active_job.queue_adapter = :solid_queue
    config.cache_store = :solid_cache_store

    # Do not expose internal routes in production
    config.action_dispatch.show_exceptions = :rescuable

    # Active Storage variant processor
    config.active_storage.variant_processor = :mini_magick
  end
end
