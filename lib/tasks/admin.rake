# frozen_string_literal: true

namespace :admin do
  desc "Grant admin to a user — EMAIL=user@example.com"
  task grant: :environment do
    email = ENV["EMAIL"].to_s.strip.downcase
    abort "Usage: bin/rails admin:grant EMAIL=user@example.com" if email.blank?

    user = User.find_by(email_address: email)
    abort "No user with email #{email}" unless user

    user.update!(admin: true)
    puts "✓ #{user.email_address} is now an admin."
  end

  desc "Revoke admin from a user — EMAIL=user@example.com"
  task revoke: :environment do
    email = ENV["EMAIL"].to_s.strip.downcase
    abort "Usage: bin/rails admin:revoke EMAIL=user@example.com" if email.blank?

    user = User.find_by(email_address: email)
    abort "No user with email #{email}" unless user

    user.update!(admin: false)
    puts "✓ #{user.email_address} is no longer an admin."
  end
end
