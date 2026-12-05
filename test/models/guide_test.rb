require "test_helper"

class GuideTest < ActiveSupport::TestCase
  def build_guide(**attrs)
    Guide.create!({
      title: "Ghid de test", slug: "g-#{SecureRandom.hex(3)}",
      category: "altele", difficulty: "incepator", estimated_time: 10
    }.merge(attrs))
  end

  test "guides are startable by default" do
    guide = build_guide
    assert_not guide.informational?
    assert guide.startable?
  end

  test "informational guides are not startable" do
    guide = build_guide(informational: true)
    assert_not guide.startable?
  end

  test "feedback is hidden below the display threshold" do
    guide = build_guide
    guide.update_columns(reviews_count: Guide::FEEDBACK_DISPLAY_THRESHOLD - 1, helpful_count: 0)
    assert_not guide.feedback_displayable?
  end

  test "feedback is shown at or above the display threshold" do
    guide = build_guide
    guide.update_columns(reviews_count: Guide::FEEDBACK_DISPLAY_THRESHOLD, helpful_count: 2)
    assert guide.feedback_displayable?
  end
end
