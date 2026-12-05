class RepurposeReviewsAsFeedback < ActiveRecord::Migration[8.1]
  def up
    add_column :reviews, :helpful, :boolean

    # Backfill binary feedback from the old star rating: 4–5★ → helpful.
    execute "UPDATE reviews SET helpful = (rating >= 4)"
    change_column_default :reviews, :helpful, true
    change_column_null    :reviews, :helpful, false

    remove_column :reviews, :rating

    # Guide aggregates: keep reviews_count as the total, add helpful tally,
    # drop the star average (ranking now uses net-helpful).
    add_column    :guides, :helpful_count, :integer, null: false, default: 0
    execute "UPDATE guides SET helpful_count = (SELECT COUNT(*) FROM reviews WHERE reviews.guide_id = guides.id AND reviews.helpful)"
    remove_column :guides, :average_rating
  end

  def down
    add_column :guides, :average_rating, :decimal, precision: 3, scale: 2, default: "0.0"
    remove_column :guides, :helpful_count

    add_column :reviews, :rating, :integer
    execute "UPDATE reviews SET rating = CASE WHEN helpful THEN 5 ELSE 1 END"
    change_column_null :reviews, :rating, false
    remove_column :reviews, :helpful
  end
end
