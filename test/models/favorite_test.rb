require "test_helper"

class FavoriteTest < ActiveSupport::TestCase
  setup do
    @user  = User.create!(email_address: "fav@example.com", password: "password123", credits: 0)
    @guide = Guide.create!(title: "Test ghid fav", slug: "test-fav-#{SecureRandom.hex(3)}",
                           category: "altele", difficulty: "incepator", estimated_time: 10)
  end

  test "one favorite per user per guide" do
    @user.favorites.create!(guide: @guide)
    dup = @user.favorites.build(guide: @guide)
    assert_not dup.valid?
  end

  test "favorited_guides returns the user's saved guides" do
    @user.favorites.create!(guide: @guide)
    assert_includes @user.favorited_guides, @guide
  end
end
