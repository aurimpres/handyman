require "test_helper"

class ElectricGateTest < ActionDispatch::IntegrationTest
  def start_session(guide)
    post guide_repair_sessions_path(guide)
    RepairSession.order(:created_at).last
  end

  test "electric safety gate requires two acknowledgements before confirm" do
    guide = Guide.create!(title: "Înlocuire priză test", slug: "priza-#{SecureRandom.hex(3)}",
                          category: "electric", difficulty: "incepator", estimated_time: 20)
    guide.steps.create!(position: 1, title: "Oprește curentul", instruction: "Oprește siguranța.",
                        safety_gate: true, gate_question: "Ai oprit curentul?")
    session = start_session(guide)

    get repair_session_path(session)
    assert_response :success
    assert_select "form[action=?]", confirm_gate_repair_session_path(session) do
      assert_select "input[type=checkbox][required]", count: 2
      assert_select "button[type=submit]"
    end
  end

  test "non-electric safety gate keeps the single confirm button" do
    guide = Guide.create!(title: "Închide apa test", slug: "apa-#{SecureRandom.hex(3)}",
                          category: "instalatii", difficulty: "incepator", estimated_time: 20)
    guide.steps.create!(position: 1, title: "Închide apa", instruction: "Închide robinetul.",
                        safety_gate: true, gate_question: "Ai închis apa?")
    session = start_session(guide)

    get repair_session_path(session)
    assert_response :success
    assert_select "input[type=checkbox]", count: 0
    assert_select "form[action=?]", confirm_gate_repair_session_path(session)
  end

  test "confirming an electric gate unlocks advancing" do
    guide = Guide.create!(title: "Priză test 2", slug: "priza2-#{SecureRandom.hex(3)}",
                          category: "electric", difficulty: "incepator", estimated_time: 20)
    guide.steps.create!(position: 1, title: "Oprește curentul", instruction: "Oprește siguranța.",
                        safety_gate: true, gate_question: "Ai oprit curentul?")
    guide.steps.create!(position: 2, title: "Scoate priza", instruction: "Deșurubează priza.")
    session = start_session(guide)

    patch confirm_gate_repair_session_path(session)
    assert session.reload.gate_confirmed_for?(session.current_step)
  end
end
