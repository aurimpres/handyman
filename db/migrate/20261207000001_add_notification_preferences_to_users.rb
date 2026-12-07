class AddNotificationPreferencesToUsers < ActiveRecord::Migration[8.1]
  def change
    # Per-category email notification opt-outs (default on). Only the categories
    # relevant to a user's role are shown in account settings, but every user
    # carries all columns for simplicity.
    add_column :users, :notify_maintenance,     :boolean, default: true, null: false
    add_column :users, :notify_guide_requests,  :boolean, default: true, null: false
    add_column :users, :notify_specialist,      :boolean, default: true, null: false
    add_column :users, :notify_admin,           :boolean, default: true, null: false
  end
end
