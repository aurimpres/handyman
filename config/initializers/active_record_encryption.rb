# Active Record encryption keys (used to encrypt User#otp_secret at rest).
#
# Production MUST supply real random values via these env vars (see
# docker-compose.prod.yml + the server .env). Generate them once with:
#   bin/rails db:encryption:init
# and paste the three values into the server .env as AR_ENCRYPTION_*.
#
# Development and test fall back to fixed, non-secret dev keys so the app works
# out of the box — never used for real data.
enc = Rails.application.config.active_record.encryption

enc.primary_key         = ENV["AR_ENCRYPTION_PRIMARY_KEY"]
enc.deterministic_key   = ENV["AR_ENCRYPTION_DETERMINISTIC_KEY"]
enc.key_derivation_salt = ENV["AR_ENCRYPTION_KEY_DERIVATION_SALT"]

if Rails.env.local?
  enc.primary_key         ||= "dev_only_ar_encryption_primary_key_000000"
  enc.deterministic_key   ||= "dev_only_ar_encryption_deterministic_0000"
  enc.key_derivation_salt ||= "dev_only_ar_encryption_derivation_salt_00"
end
