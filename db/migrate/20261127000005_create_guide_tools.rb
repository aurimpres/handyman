class CreateGuideTools < ActiveRecord::Migration[8.0]
  def change
    create_table :guide_tools do |t|
      t.references :guide, null: false, foreign_key: true
      t.references :tool,  null: false, foreign_key: true
      t.integer    :quantity, default: 1
      t.boolean    :required, null: false, default: true

      t.timestamps
    end

    add_index :guide_tools, %i[guide_id tool_id], unique: true
  end
end
