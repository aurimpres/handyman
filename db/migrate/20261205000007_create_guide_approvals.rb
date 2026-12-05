class CreateGuideApprovals < ActiveRecord::Migration[8.1]
  def change
    create_table :guide_approvals do |t|
      t.references :guide, null: false, foreign_key: true
      t.references :specialist_profile, null: false, foreign_key: true
      t.boolean :confirmed_by_admin, null: false, default: false
      t.bigint :confirmed_by_id
      t.datetime :confirmed_at
      t.text :note

      t.timestamps
    end
    add_index :guide_approvals, %i[guide_id specialist_profile_id], unique: true
    add_index :guide_approvals, :confirmed_by_admin
  end
end
