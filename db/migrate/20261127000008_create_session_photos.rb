class CreateSessionPhotos < ActiveRecord::Migration[8.0]
  def change
    create_table :session_photos do |t|
      t.references :repair_session, null: false, foreign_key: true
      t.references :step,           null: true,  foreign_key: true
      t.datetime   :purge_at

      t.timestamps
    end

    add_index :session_photos, :purge_at
  end
end
