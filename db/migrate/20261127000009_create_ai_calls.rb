class CreateAiCalls < ActiveRecord::Migration[8.0]
  def change
    create_table :ai_calls do |t|
      t.references :repair_session, null: true, foreign_key: true
      t.string     :model,          null: false
      t.integer    :input_tokens
      t.integer    :output_tokens
      t.integer    :duration_ms
      t.integer    :estimated_cost_cents, default: 0
      t.string     :call_type        # "guide_match" | "ask" | "vision" | "embedding"

      t.timestamps
    end

    add_index :ai_calls, :created_at
    add_index :ai_calls, :call_type
  end
end
