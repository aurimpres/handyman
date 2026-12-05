class CreateHomeItems < ActiveRecord::Migration[8.1]
  def change
    create_table :home_items do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name, null: false
      t.string :category, null: false, default: "altele"
      t.string :brand
      t.string :model
      t.text :notes
      t.date :installed_on
      t.date :last_maintenance_on

      t.timestamps
    end
    add_index :home_items, [ :user_id, :created_at ]
  end
end
