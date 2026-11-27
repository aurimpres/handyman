class CreateRepairSessions < ActiveRecord::Migration[8.0]
  def change
    create_table :repair_sessions do |t|
      t.references :guide,                 null: false, foreign_key: true
      t.integer    :current_step_position, null: false, default: 1
      t.string     :status,               null: false, default: "active"
      t.string     :session_token,        null: false
      t.string     :confirmed_gates,      array: true, default: []

      t.timestamps
    end

    add_index :repair_sessions, :session_token, unique: true
    add_index :repair_sessions, :status
  end
end
