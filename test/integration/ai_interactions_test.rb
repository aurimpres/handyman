require "test_helper"

class AiInteractionsTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.create!(email_address: "hist@example.com", password: "password123", credits: 0)
  end

  def create_interaction(**overrides)
    @user.ai_interactions.create!({
      kind: "text", query_text: "întrebare test", answer_text: "răspuns", status: "ok"
    }.merge(overrides))
  end

  test "index requires authentication" do
    get ai_interactions_path
    assert_redirected_to new_session_path
  end

  test "index lists the user's own history" do
    mine = create_interaction
    sign_in_as @user
    get ai_interactions_path
    assert_response :success
    assert_match mine.query_text, response.body
  end

  test "sharing an ok interaction makes it public" do
    i = create_interaction(status: "ok")
    sign_in_as @user
    patch ai_interaction_path(i), params: { shared: "true" }
    assert i.reload.shared?
    assert i.shared_at.present?
  end

  test "a text interaction is shareable even when status is not ok" do
    i = create_interaction(kind: "text", status: "unclear")
    sign_in_as @user
    patch ai_interaction_path(i), params: { shared: "true" }
    assert i.reload.shared?
  end

  test "cannot share an unclear photo interaction" do
    i = create_interaction(kind: "photo", status: "unclear")
    sign_in_as @user
    patch ai_interaction_path(i), params: { shared: "true" }
    assert_not i.reload.shared?
  end

  test "retracting a shared interaction" do
    i = create_interaction(status: "ok", shared: true, shared_at: Time.current)
    sign_in_as @user
    patch ai_interaction_path(i), params: { shared: "false" }
    assert_not i.reload.shared?
  end

  test "destroy removes a single interaction" do
    i = create_interaction
    sign_in_as @user
    assert_difference -> { @user.ai_interactions.count }, -1 do
      delete ai_interaction_path(i)
    end
  end

  test "destroy_all wipes the whole history" do
    create_interaction
    create_interaction(shared: true)
    sign_in_as @user
    delete destroy_all_ai_interactions_path
    assert_equal 0, @user.ai_interactions.count
  end

  test "a user cannot touch another user's interaction" do
    other = User.create!(email_address: "other@example.com", password: "password123", credits: 0)
    theirs = other.ai_interactions.create!(kind: "text", query_text: "x", answer_text: "y", status: "ok")
    sign_in_as @user
    delete ai_interaction_path(theirs)
    assert_response :not_found
    assert AiInteraction.exists?(theirs.id)
  end
end
