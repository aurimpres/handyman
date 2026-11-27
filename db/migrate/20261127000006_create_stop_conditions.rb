class CreateStopConditions < ActiveRecord::Migration[8.0]
  def change
    create_table :stop_conditions do |t|
      t.references :guide,        null: false, foreign_key: true
      t.string     :description,  null: false
      t.text       :user_message, null: false

      t.timestamps
    end
  end
end
