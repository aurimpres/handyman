class CreateSpecialistProfiles < ActiveRecord::Migration[8.1]
  def change
    create_table :specialist_profiles do |t|
      t.references :user, null: false, foreign_key: true, index: { unique: true }
      t.integer :status, null: false, default: 0
      t.string :display_name, null: false
      t.string :slug, null: false
      t.string :category
      t.string :phone
      t.boolean :phone_public, null: false, default: true
      t.string :website
      t.string :address
      t.text :description
      t.boolean :featured, null: false, default: false
      t.integer :call_clicks_count, null: false, default: 0
      t.datetime :approved_at
      t.bigint :approved_by_id

      t.timestamps
    end
    add_index :specialist_profiles, :slug, unique: true
    add_index :specialist_profiles, :status
    add_index :specialist_profiles, :featured
  end
end
