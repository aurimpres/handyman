ENV["BUNDLE_GEMFILE"] ||= File.expand_path("../Gemfile", __dir__)

require "bundler/setup"
require "bootsnap/setup"

# Load .env in production if present (server deployment without system env vars)
if ENV["RAILS_ENV"] == "production" || ENV.fetch("RAILS_ENV", nil).nil?
  env_file = File.expand_path("../../.env", __FILE__)
  if File.exist?(env_file)
    File.foreach(env_file) do |line|
      next if line.strip.empty? || line.strip.start_with?("#")
      key, value = line.strip.split("=", 2)
      ENV[key] ||= value&.gsub(/\A['"]|['"]\z/, "") if key
    end
  end
end
