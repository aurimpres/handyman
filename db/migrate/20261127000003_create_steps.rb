class CreateSteps < ActiveRecord::Migration[8.0]
  def change
    create_table :steps do |t|
      t.references :guide,       null: false, foreign_key: true
      t.integer    :position,    null: false
      t.string     :title,       null: false
      t.text       :instruction, null: false
      t.boolean    :safety_gate, null: false, default: false
      t.text       :gate_question

      t.timestamps
    end

    add_index :steps, %i[guide_id position], unique: true
  end
end
