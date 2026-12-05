require "test_helper"

class ReviewTest < ActiveSupport::TestCase
  setup do
    @user  = User.create!(email_address: "r1@example.com", password: "password123", credits: 0)
    @guide = Guide.create!(title: "Test ghid", slug: "test-ghid-#{SecureRandom.hex(3)}",
                           category: "altele", difficulty: "incepator", estimated_time: 10)
  end

  test "helpful must be a boolean" do
    assert Review.new(user: @user, guide: @guide, helpful: true).valid?
    assert Review.new(user: @user, guide: @guide, helpful: false).valid?
    assert_not Review.new(user: @user, guide: @guide, helpful: nil).valid?
  end

  test "one review per user per guide" do
    Review.create!(user: @user, guide: @guide, helpful: true)
    dup = Review.new(user: @user, guide: @guide, helpful: false)
    assert_not dup.valid?
  end

  test "guide feedback cache updates on save and destroy" do
    review = Review.create!(user: @user, guide: @guide, helpful: true)
    @guide.reload
    assert_equal 1, @guide.reviews_count
    assert_equal 1, @guide.helpful_count
    assert_equal 100, @guide.helpful_percentage

    review.update!(helpful: false)
    @guide.reload
    assert_equal 1, @guide.reviews_count
    assert_equal 0, @guide.helpful_count
    assert_equal 0, @guide.helpful_percentage

    review.destroy
    @guide.reload
    assert_equal 0, @guide.reviews_count
    assert_equal 0, @guide.helpful_count
  end

  test "best_rated orders by net-helpful" do
    other = Guide.create!(title: "Alt ghid", slug: "alt-#{SecureRandom.hex(3)}",
                          category: "altele", difficulty: "incepator", estimated_time: 5)
    u2 = User.create!(email_address: "r2@example.com", password: "password123", credits: 0)

    # @guide: 2 helpful, 0 not → net +2. other: 1 helpful, 1 not → net 0.
    Review.create!(user: @user, guide: @guide, helpful: true)
    Review.create!(user: u2,    guide: @guide, helpful: true)
    Review.create!(user: @user, guide: other,  helpful: true)
    Review.create!(user: u2,    guide: other,  helpful: false)

    assert_equal @guide, Guide.best_rated.where(id: [ @guide.id, other.id ]).first
  end

  test "rejects a non-image finished photo" do
    review = Review.new(user: @user, guide: @guide, helpful: true)
    review.finished_photo.attach(
      io: StringIO.new("not an image"), filename: "x.txt", content_type: "text/plain"
    )
    assert_not review.valid?
    assert review.errors[:finished_photo].any?
  end
end
