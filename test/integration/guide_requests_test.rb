require "test_helper"

class GuideRequestsTest < ActionDispatch::IntegrationTest
  # Run the block with GuideGenerator.call replaced by a stub returning `guide`,
  # so the admin flow is exercised without a real LLM call.
  def with_generator_returning(guide)
    original = GuideGenerator.method(:call)
    GuideGenerator.define_singleton_method(:call) { |*, **| guide }
    yield
  ensure
    GuideGenerator.define_singleton_method(:call, original)
  end

  setup do
    @user  = User.create!(email_address: "req@example.com", password: "password123")
    @admin = User.create!(email_address: "radm@example.com", password: "password123", admin: true)
  end

  test "user submits a guide request" do
    sign_in_as @user
    assert_difference -> { GuideRequest.count } => 1 do
      post guide_requests_path, params: { guide_request: { query_text: "Cum schimb termostatul centralei?" } }
    end
    assert @user.guide_requests.last.pending?
  end

  test "too-short request is rejected" do
    sign_in_as @user
    assert_no_difference -> { GuideRequest.count } do
      post guide_requests_path, params: { guide_request: { query_text: "hi" } }
    end
    assert_response :unprocessable_entity
  end

  test "admin generates a guide from a request (AI stubbed) and publishes it" do
    req = @user.guide_requests.create!(query_text: "Montare suport raft pe perete")
    guide = Guide.create!(title: "Montare suport raft", slug: "msr-#{SecureRandom.hex(3)}",
                          category: "altele", difficulty: "incepator", estimated_time: 20)
    sign_in_as @admin

    with_generator_returning(guide) do
      post generate_admin_guide_request_path(req), params: { title: "Montare suport raft", category: "altele" }
    end

    assert_redirected_to admin_guide_requests_path
    req.reload
    assert req.published?
    assert_equal guide, req.guide
  end

  test "admin rejects a request" do
    req = @user.guide_requests.create!(query_text: "Ceva nepotrivit aici")
    sign_in_as @admin
    patch reject_admin_guide_request_path(req), params: { notes: "În afara scopului" }
    assert req.reload.rejected?
  end

  test "guide requests admin is admin-only" do
    sign_in_as @user
    get admin_guide_requests_path
    assert_redirected_to root_path
  end
end
