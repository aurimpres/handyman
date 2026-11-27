class CreateTools < ActiveRecord::Migration[8.0]
  def change
    create_table :tools do |t|
      t.string :name,        null: false
      t.text   :description
      t.string :category,    null: false, default: "generale"

      t.timestamps
    end

    add_index :tools, :name, unique: true
    add_index :tools, :category
  end
end
