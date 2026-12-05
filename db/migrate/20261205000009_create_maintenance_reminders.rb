class CreateMaintenanceReminders < ActiveRecord::Migration[8.1]
  def change
    create_table :maintenance_reminders do |t|
      t.references :home_item, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :task, null: false
      t.integer :interval_months, null: false, default: 12
      t.date :next_due_on, null: false
      t.references :guide, foreign_key: true, null: true
      t.date :last_notified_on
      t.boolean :active, null: false, default: true

      t.timestamps
    end
    add_index :maintenance_reminders, [ :active, :next_due_on ]
  end
end
