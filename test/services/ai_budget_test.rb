require "test_helper"

class AiBudgetTest < ActiveSupport::TestCase
  setup { @cache = ActiveSupport::Cache::MemoryStore.new }

  def with_limit(value)
    old = ENV["AI_DAILY_LIMIT"]
    ENV["AI_DAILY_LIMIT"] = value
    yield
  ensure
    ENV["AI_DAILY_LIMIT"] = old
  end

  test "record_call increments the daily count" do
    assert_equal 0, AiBudget.count(@cache)
    AiBudget.record_call(@cache)
    AiBudget.record_call(@cache)
    assert_equal 2, AiBudget.count(@cache)
  end

  test "exceeded? becomes true at the limit" do
    with_limit("2") do
      assert_not AiBudget.exceeded?(@cache)
      AiBudget.record_call(@cache)
      assert_not AiBudget.exceeded?(@cache)
      AiBudget.record_call(@cache)
      assert AiBudget.exceeded?(@cache)
    end
  end

  test "a limit of 0 disables the ceiling" do
    with_limit("0") do
      AiBudget.record_call(@cache)
      assert_not AiBudget.exceeded?(@cache)
    end
  end
end
