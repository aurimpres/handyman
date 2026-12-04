class AddAdminToUsers < ActiveRecord::Migration[8.1]
  def up
    add_column :users, :admin, :boolean, default: false, null: false

    # Promote the earliest account (the site owner) to administrator.
    User.reset_column_information
    User.order(:created_at).first&.update_column(:admin, true)
  end

  def down
    remove_column :users, :admin
  end
end
