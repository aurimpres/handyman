require "test_helper"

class AdminGuideAnnounceTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  setup do
    @original_adapter = ActiveJob::Base.queue_adapter
    ActiveJob::Base.queue_adapter = :test
    @admin = User.create!(email_address: "ann-admin@example.com", password: "password123", admin: true)
    @guide = Guide.create!(title: "Ghid nou grădină", slug: "ghid-nou-#{SecureRandom.hex(3)}",
                           category: "gradina", difficulty: "incepator", estimated_time: 20, description: "x")
    # An opted-in recipient.
    User.create!(email_address: "sub@example.com", password: "password123", notify_updates: true)
  end

  teardown { ActiveJob::Base.queue_adapter = @original_adapter }

  test "admin guides index renders with the announce button" do
    sign_in_as @admin
    get admin_guides_path
    assert_response :success
    assert_select "form[action=?]", announce_admin_guide_path(@guide)
  end

  test "announcing enqueues the broadcast and stamps announced_at" do
    sign_in_as @admin
    assert_enqueued_with(job: GuideBroadcastJob) do
      post announce_admin_guide_path(@guide)
    end
    assert_redirected_to admin_guides_path
    assert @guide.reload.announced_at.present?
  end

  test "a guide cannot be announced twice" do
    @guide.update_column(:announced_at, 1.day.ago)
    sign_in_as @admin
    assert_no_enqueued_jobs(only: GuideBroadcastJob) do
      post announce_admin_guide_path(@guide)
    end
    assert_match "deja anunțat", flash[:alert]
  end

  test "non-admins cannot announce" do
    user = User.create!(email_address: "plain-ann@example.com", password: "password123")
    sign_in_as user
    post announce_admin_guide_path(@guide)
    assert_redirected_to root_path
    assert_nil @guide.reload.announced_at
  end
end
