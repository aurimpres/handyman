class CreateGuides < ActiveRecord::Migration[8.0]
  def change
    create_table :guides do |t|
      t.string  :title,              null: false
      t.string  :slug,               null: false
      t.string  :category,           null: false
      t.integer :difficulty,         null: false, default: 0
      t.integer :estimated_time,     null: false, comment: "minutes"
      t.boolean :requires_power_off, null: false, default: false
      t.vector  :embedding,          limit: 768

      t.timestamps
    end

    add_index :guides, :slug, unique: true
    add_index :guides, :category
  end
end
