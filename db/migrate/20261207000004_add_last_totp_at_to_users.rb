class AddLastTotpAtToUsers < ActiveRecord::Migration[8.1]
  def change
    # Unix timestamp of the last accepted TOTP step — lets us reject replays of
    # the same code within its validity window.
    add_column :users, :last_totp_at, :bigint
  end
end
