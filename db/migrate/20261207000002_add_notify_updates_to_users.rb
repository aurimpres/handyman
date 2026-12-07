class AddNotifyUpdatesToUsers < ActiveRecord::Migration[8.1]
  def change
    # Broadcast category (default on): new guides + product/feature announcements.
    # Shown to every user, unlike the role-specific categories.
    add_column :users, :notify_updates, :boolean, default: true, null: false
  end
end
