require "test_helper"

class AiInteractionTest < ActiveSupport::TestCase
  setup do
    @user = User.create!(email_address: "ai@example.com", password: "password123", credits: 0)
  end

  def build_interaction(**overrides)
    @user.ai_interactions.create!({
      kind: "text", query_text: "cum schimb un bec", answer_text: "Oprește curentul.", status: "ok"
    }.merge(overrides))
  end

  test "public_shared returns only shared, non-hidden entries ordered by net score" do
    low  = build_interaction(shared: true, shared_at: 1.hour.ago, likes_count: 1, dislikes_count: 0)
    high = build_interaction(shared: true, shared_at: 2.hours.ago, likes_count: 9, dislikes_count: 1)
    build_interaction(shared: false)                         # private
    build_interaction(shared: true, hidden: true)            # hidden

    assert_equal [ high, low ], AiInteraction.public_shared.to_a
  end

  test "net_score is likes minus dislikes" do
    assert_equal 3, build_interaction(likes_count: 5, dislikes_count: 2).net_score
  end

  test "text is always shareable; photo gated on ok status" do
    assert build_interaction(kind: "text", status: "unclear").shareable?
    assert build_interaction(kind: "photo", status: "ok").shareable?
    assert_not build_interaction(kind: "photo", status: "unclear").shareable?
  end

  test "share! refuses when not shareable" do
    i = build_interaction(kind: "photo", status: "unclear")
    assert_not i.share!
    assert_not i.reload.shared?
  end

  test "register_vote auto-hides at the dislike threshold" do
    Setting.set("dislike_threshold", "2")
    i = build_interaction(shared: true)
    i.register_vote("dislike")
    assert_not i.hidden?
    i.register_vote("dislike")
    assert i.hidden?
  end

  test "deleting the user keeps shared entries (anonymized) and drops private ones" do
    shared  = build_interaction(shared: true)
    private = build_interaction(shared: false)
    @user.destroy

    assert_nil AiInteraction.find_by(id: private.id)
    assert_nil shared.reload.user_id
  end
end
