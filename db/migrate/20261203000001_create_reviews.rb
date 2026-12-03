class CreateReviews < ActiveRecord::Migration[8.0]
  def change
    create_table :reviews do |t|
      t.references :user,  null: false, foreign_key: true
      t.references :guide, null: false, foreign_key: true
      t.integer :rating, null: false
      t.text :body

      t.timestamps
    end

    add_index :reviews, [ :user_id, :guide_id ], unique: true

    add_column :guides, :reviews_count, :integer, null: false, default: 0
    add_column :guides, :average_rating, :decimal, precision: 3, scale: 2, null: false, default: 0.0
  end
end
