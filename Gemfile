source "https://rubygems.org"

ruby "~> 3.3"

gem "rails", "~> 8.0"
gem "puma", ">= 5.0"

# Database
gem "pg", "~> 1.1"
gem "neighbor"           # pgvector semantic search

# Asset pipeline (no Node build step)
gem "propshaft"
gem "importmap-rails"
gem "turbo-rails"
gem "stimulus-rails"
gem "tailwindcss-rails"

# Solid backends (no Redis)
gem "solid_queue"
gem "solid_cache"
gem "solid_cable"

# AI
gem "ruby_llm", ">= 1.7"

# Active Storage image resizing (>= 2.0.1 fixes GHSA-v99p-m5vm-fqqc).
# mini_magick is required explicitly: image_processing 2.x no longer pulls it in,
# and we use the :mini_magick variant processor (ImageMagick) — without it every
# variant 500s with a LoadError.
gem "image_processing", ">= 2.0.1"
gem "mini_magick", "~> 5.0"

# Deploy (optional – uncomment if switching to Docker/Kamal later)
# gem "kamal", require: false

# Auth
gem "bcrypt", "~> 3.1"
gem "rotp"     # TOTP two-factor codes
gem "rqrcode"  # QR code for authenticator-app setup

# Payments
gem "stripe", "~> 13.0"

# Performance
gem "bootsnap", require: false

# Windows / JRuby time-zone data
gem "tzinfo-data", platforms: %i[windows jruby]

group :development, :test do
  gem "debug", platforms: %i[mri windows], require: "debug/prelude"
  gem "dotenv-rails"
  gem "brakeman", require: false
  gem "bundler-audit", require: false
  gem "rubocop-rails-omakase", require: false
end

group :development do
  gem "web-console"
end

group :test do
  gem "capybara"
  gem "selenium-webdriver"
  gem "webmock"   # mock AI HTTP calls in tests
end
