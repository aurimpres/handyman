require "test_helper"

class SharedQuestionsTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.create!(email_address: "sq@example.com", password: "password123", credits: 0)
  end

  def shared(**overrides)
    @user.ai_interactions.create!({
      kind: "text", query_text: "cum desfund chiuveta", answer_text: "folosește o ventuză",
      status: "ok", shared: true, shared_at: Time.current
    }.merge(overrides))
  end

  test "public index shows shared questions without login" do
    q = shared
    get shared_questions_path
    assert_response :success
    assert_match q.query_text, response.body
  end

  test "hidden questions are not listed" do
    q = shared(hidden: true)
    get shared_questions_path
    assert_no_match q.query_text, response.body
  end

  test "show renders a single shared question" do
    q = shared
    get shared_question_path(q)
    assert_response :success
    assert_match q.query_text, response.body
  end

  test "voting like increments the count" do
    q = shared
    post vote_shared_question_path(q), params: { kind: "like" }, as: :json
    assert_response :success
    assert_equal 1, q.reload.likes_count
  end

  test "a visitor cannot vote twice on the same question" do
    q = shared
    post vote_shared_question_path(q), params: { kind: "like" }, as: :json
    post vote_shared_question_path(q), params: { kind: "like" }, as: :json
    assert_response :unprocessable_entity
    assert_equal 1, q.reload.likes_count
  end

  test "disliking past the threshold hides the question" do
    Setting.set("dislike_threshold", "1")
    q = shared
    post vote_shared_question_path(q), params: { kind: "dislike" }, as: :json
    assert q.reload.hidden?
  end
end
