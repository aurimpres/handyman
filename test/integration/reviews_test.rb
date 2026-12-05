require "test_helper"

class ReviewsTest < ActionDispatch::IntegrationTest
  setup do
    @user  = User.create!(email_address: "fb@example.com", password: "password123", credits: 0)
    @guide = Guide.create!(title: "Feedback ghid", slug: "fb-#{SecureRandom.hex(3)}",
                           category: "altele", difficulty: "incepator", estimated_time: 5)
  end

  test "create requires authentication" do
    post guide_review_path(@guide), params: { review: { helpful: "true" } }
    assert_redirected_to new_session_path
  end

  test "logged-in user submits helpful feedback" do
    sign_in_as @user
    assert_difference -> { @guide.reviews.count }, 1 do
      post guide_review_path(@guide), params: { review: { helpful: "true", body: "Clar!" } }
    end
    review = @guide.reviews.last
    assert review.helpful?
    assert_equal "Clar!", review.body
    assert_equal 1, @guide.reload.helpful_count
  end

  test "resubmitting updates the existing feedback" do
    sign_in_as @user
    post guide_review_path(@guide), params: { review: { helpful: "true" } }
    assert_no_difference -> { @guide.reviews.count } do
      post guide_review_path(@guide), params: { review: { helpful: "false" } }
    end
    assert_not @guide.reviews.last.helpful?
    assert_equal 0, @guide.reload.helpful_count
  end

  test "feedback can include a finished-work photo" do
    sign_in_as @user
    file = fixture_file_upload("sample.png", "image/png")
    post guide_review_path(@guide), params: { review: { helpful: "true", finished_photo: file } }
    assert @guide.reviews.last.finished_photo.attached?
  end

  test "redirect_to returns the user to an internal path" do
    sign_in_as @user
    post guide_review_path(@guide), params: { review: { helpful: "true" }, redirect_to: "/intrebari" }
    assert_redirected_to "/intrebari"
  end

  test "redirect_to ignores external URLs" do
    sign_in_as @user
    post guide_review_path(@guide), params: { review: { helpful: "true" }, redirect_to: "//evil.com" }
    assert_redirected_to guide_path(@guide)
  end

  test "feedback list does not expose the reviewer's email" do
    reviewer = User.create!(email_address: "zzqreviewer@example.com", password: "password123", credits: 0)
    sign_in_as reviewer
    post guide_review_path(@guide), params: { review: { helpful: "true" } }

    get guide_path(@guide)
    assert_match "Utilizator", response.body
    assert_no_match(/zzqreviewer/, response.body)
  end

  test "destroy removes the user's feedback" do
    sign_in_as @user
    @guide.reviews.create!(user: @user, helpful: true)
    assert_difference -> { @guide.reviews.count }, -1 do
      delete guide_review_path(@guide)
    end
  end
end
