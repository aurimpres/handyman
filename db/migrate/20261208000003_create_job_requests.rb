class CreateJobRequests < ActiveRecord::Migration[8.1]
  def change
    create_table :job_requests do |t|
      t.references :specialist_profile, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true           # login required
      t.references :ai_interaction, foreign_key: true              # optional AI diagnosis link
      t.text     :problem_text, null: false
      t.string   :category
      t.string   :contact_name
      t.string   :contact_phone, null: false
      t.string   :contact_email
      t.jsonb    :fisa, default: {}, null: false                   # AI-structured work order snapshot
      t.string   :status, default: "sent", null: false
      t.timestamps
    end
  end
end
