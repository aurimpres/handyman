class CreateGuideRequests < ActiveRecord::Migration[8.1]
  def change
    create_table :guide_requests do |t|
      t.references :user, null: false, foreign_key: true
      t.text :query_text, null: false
      t.string :status, null: false, default: "pending"
      t.references :guide, foreign_key: true, null: true
      t.text :notes

      t.timestamps
    end
    add_index :guide_requests, [ :status, :created_at ]
  end
end
