require "test_helper"

class RepairSessionSaveTest < ActionDispatch::IntegrationTest
  setup do
    @guide = Guide.create!(title: "Schimbă un bec", slug: "bec-#{SecureRandom.hex(3)}",
                           category: "electric", difficulty: "incepator", estimated_time: 5)
    @guide.steps.create!(position: 1, title: "Oprește curentul", instruction: "...")
    # Create through the controller so this test's browser session *owns* it
    # (ownership is required by the IDOR authorization).
    post guide_repair_sessions_path(@guide)
    @session = RepairSession.order(:created_at).last
    @session.ai_calls.create!(model: "gemini", call_type: "ask", prompt: "ce șurubelniță folosesc?",
                              response: { "answer" => "Una cu cap plat.", "confidence" => "high", "stop" => false })
    @session.ai_calls.create!(model: "gemini", call_type: "ask", prompt: "e periculos?",
                              response: { "answer" => "Oprește întâi curentul.", "confidence" => "low", "stop" => true })
    @session.update!(status: :completed)
  end

  test "a non-owner cannot view the session" do
    other = open_session
    other.get repair_session_path(@session)
    assert_equal 404, other.response.status
  end

  test "a non-owner cannot save the session" do
    other = open_session
    other.post save_repair_session_path(@session)
    assert_equal 404, other.response.status
  end

  test "finish screen renders the save prompt for a guest" do
    get repair_session_path(@session)
    assert_response :success
    assert_select "form[action=?]", save_repair_session_path(@session)
  end

  test "finish screen shows saved state once imported" do
    user = User.create!(email_address: "seen@example.com", password: "password123", credits: 0)
    @session.save_for!(user)
    get repair_session_path(@session)
    assert_response :success
    assert_match "Salvat în contul tău", response.body
  end

  test "logged-in user saves guide and imports the conversation" do
    user = User.create!(email_address: "rs@example.com", password: "password123", credits: 0)
    sign_in_as user

    assert_difference -> { user.ai_interactions.count } => 2,
                      -> { user.favorites.count } => 1 do
      post save_repair_session_path(@session)
    end
    assert_redirected_to ai_interactions_path
    assert @session.reload.saved_at.present?

    # Imported repair-session answers are on-topic guidance → shareable ("ok").
    assert_equal %w[ok ok], user.ai_interactions.pluck(:status)
    assert user.ai_interactions.all?(&:shareable?)
    assert_includes user.favorited_guides, @guide
  end

  test "saving is idempotent" do
    user = User.create!(email_address: "rs2@example.com", password: "password123", credits: 0)
    sign_in_as user
    post save_repair_session_path(@session)
    assert_no_difference -> { user.ai_interactions.count } do
      post save_repair_session_path(@session)
    end
  end

  test "guest is routed to registration, then the new account gets the import" do
    post save_repair_session_path(@session)
    assert_redirected_to new_registration_path

    assert_difference -> { AiInteraction.count } => 2, -> { Favorite.count } => 1 do
      post registration_path, params: { user: {
        email_address: "newbie@example.com", password: "password123", password_confirmation: "password123"
      } }
    end

    user = User.find_by(email_address: "newbie@example.com")
    assert_includes user.favorited_guides, @guide
    assert @session.reload.saved_at.present?
  end

  test "answers with blank text are skipped" do
    user = User.create!(email_address: "rs3@example.com", password: "password123", credits: 0)
    @session.ai_calls.create!(model: "gemini", call_type: "ask", response: { "answer" => "" })
    sign_in_as user
    post save_repair_session_path(@session)
    assert_equal 2, user.ai_interactions.count # the empty one is not imported
  end
end
