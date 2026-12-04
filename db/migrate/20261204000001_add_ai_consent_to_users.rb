class AddAiConsentToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :ai_consent_at, :datetime
  end
end
