class AddTwoFactorAuth < ActiveRecord::Migration[8.1]
  def change
    change_table :users, bulk: true do |t|
      t.string   :otp_secret            # TOTP shared secret (encrypted at rest)
      t.datetime :totp_confirmed_at     # set once the admin confirms TOTP setup
      t.boolean  :email_otp_enabled, default: false, null: false
      t.string   :login_otp_digest      # hashed email login code
      t.datetime :login_otp_sent_at     # email login code issued-at (for expiry)
    end

    # Single-use recovery codes (hashed) for admins who lose their authenticator.
    create_table :recovery_codes do |t|
      t.references :user, null: false, foreign_key: true
      t.string   :code_digest, null: false
      t.datetime :consumed_at
      t.timestamps
    end

    # "Remember this device 30 days" — the cookie holds the raw token, we store
    # only its digest so it's revocable and useless if the DB leaks.
    create_table :trusted_devices do |t|
      t.references :user, null: false, foreign_key: true
      t.string   :token_digest, null: false
      t.datetime :expires_at,   null: false
      t.string   :user_agent
      t.datetime :last_used_at
      t.timestamps
    end
    add_index :trusted_devices, :token_digest, unique: true
  end
end
