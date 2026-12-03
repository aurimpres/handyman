require "test_helper"

class ReviewTest < ActiveSupport::TestCase
  setup do
    @user  = User.create!(email_address: "r1@example.com", password: "password123", credits: 0)
    @guide = Guide.create!(title: "Test ghid", slug: "test-ghid-#{SecureRandom.hex(3)}",
                           category: "altele", difficulty: "incepator", estimated_time: 10)
  end

  test "rating must be between 1 and 5" do
    assert Review.new(user: @user, guide: @guide, rating: 3).valid?
    assert_not Review.new(user: @user, guide: @guide, rating: 0).valid?
    assert_not Review.new(user: @user, guide: @guide, rating: 6).valid?
    assert_not Review.new(user: @user, guide: @guide, rating: nil).valid?
  end

  test "one review per user per guide" do
    Review.create!(user: @user, guide: @guide, rating: 4)
    dup = Review.new(user: @user, guide: @guide, rating: 2)
    assert_not dup.valid?
  end

  test "guide rating cache updates on save and destroy" do
    review = Review.create!(user: @user, guide: @guide, rating: 4)
    @guide.reload
    assert_equal 1, @guide.reviews_count
    assert_in_delta 4.0, @guide.average_rating.to_f, 0.001

    review.destroy
    @guide.reload
    assert_equal 0, @guide.reviews_count
    assert_in_delta 0.0, @guide.average_rating.to_f, 0.001
  end

  test "best_rated orders by average rating" do
    other = Guide.create!(title: "Alt ghid", slug: "alt-#{SecureRandom.hex(3)}",
                          category: "altele", difficulty: "incepator", estimated_time: 5)
    Review.create!(user: @user, guide: @guide, rating: 5)
    assert_equal @guide, Guide.best_rated.where(id: [ @guide.id, other.id ]).first
  end
end
