class CreateAiInteractions < ActiveRecord::Migration[8.1]
  def change
    create_table :ai_interactions do |t|
      # Nullable: on account deletion, shared items are anonymized (user_id → null),
      # private items are deleted outright.
      t.references :user, null: true, foreign_key: true
      t.references :matched_guide, null: true, foreign_key: { to_table: :guides }

      t.string  :kind, null: false, default: "text" # text | photo
      t.text    :query_text
      t.text    :answer_text
      t.string  :status # ok | unclear | unavailable
      t.boolean :shared, null: false, default: false
      t.datetime :shared_at
      t.integer :likes_count, null: false, default: 0
      t.integer :dislikes_count, null: false, default: 0
      t.boolean :hidden, null: false, default: false

      t.timestamps
    end

    add_index :ai_interactions, [ :user_id, :created_at ]
    add_index :ai_interactions, [ :shared, :hidden ]
  end
end
