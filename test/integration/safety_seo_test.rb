require "test_helper"

class SafetySeoTest < ActionDispatch::IntegrationTest
  setup do
    @guide = Guide.create!(title: "Montare etajeră", slug: "etajera-#{SecureRandom.hex(3)}",
                           category: "altele", difficulty: "incepator", estimated_time: 20,
                           description: "Montezi o etajeră pe perete.")
    @guide.steps.create!(position: 1, title: "Marchează", instruction: "Marchează găurile pe perete.")
    @guide.steps.create!(position: 2, title: "Fixează", instruction: "Fixează etajera cu dibluri.")

    @informational = Guide.create!(title: "Borne tablou", slug: "borne-#{SecureRandom.hex(3)}",
                                   category: "electric", difficulty: "avansat", estimated_time: 30,
                                   informational: true)
    @informational.steps.create!(position: 1, title: "Info", instruction: "Doar informativ.")
  end

  # ── #56 Informational guides ──
  test "informational guide show hides the start CTA and warns to call a specialist" do
    get guide_path(@informational)
    assert_response :success
    assert_select "a", text: /Începe reparația/, count: 0
    assert_match "specialist autorizat", response.body
  end

  test "cannot open the start screen for an informational guide" do
    get new_guide_repair_session_path(@informational)
    assert_redirected_to guide_path(@informational)
  end

  test "cannot create a session for an informational guide" do
    assert_no_difference -> { RepairSession.count } do
      post guide_repair_sessions_path(@informational)
    end
    assert_redirected_to guide_path(@informational)
  end

  test "a normal guide can still be started" do
    get new_guide_repair_session_path(@guide)
    assert_response :success
  end

  # ── #62 Feedback threshold ──
  test "guide with sparse feedback shows no feedback aggregate" do
    @guide.update_columns(reviews_count: 1, helpful_count: 0)
    get guide_path(@guide)
    assert_response :success
    assert_no_match "Niciun feedback", response.body
    assert_no_match(/din 1\b/, response.body)
  end

  # ── #63 noindex on repair sessions ──
  test "repair session start screen is noindex" do
    get new_guide_repair_session_path(@guide)
    assert_select "meta[name=robots][content=?]", "noindex, nofollow"
  end

  # ── #64 sitemap ──
  test "sitemap lists guides with lastmod and excludes informational nothing special" do
    get sitemap_path(format: :xml)
    assert_response :success
    assert_match "<urlset", response.body
    assert_match guide_path(@guide), response.body
    assert_match "<lastmod>", response.body
  end

  # ── #65 HowTo JSON-LD ──
  test "startable guide emits HowTo JSON-LD" do
    get guide_path(@guide)
    assert_match '"@type":"HowTo"', response.body
    assert_match '"HowToStep"', response.body
  end

  test "informational guide does not emit HowTo JSON-LD" do
    get guide_path(@informational)
    assert_no_match '"@type":"HowTo"', response.body
  end
end
