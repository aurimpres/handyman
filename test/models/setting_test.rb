require "test_helper"

class SettingTest < ActiveSupport::TestCase
  test "fetch returns the known default when unset" do
    assert_equal "5", Setting.fetch("dislike_threshold")
  end

  test "fetch returns the given default over the known default" do
    assert_equal "9", Setting.fetch("dislike_threshold", "9")
    assert_nil Setting.fetch("unknown_key")
  end

  test "set stores and fetch reads back the value" do
    Setting.set("dislike_threshold", 12)
    assert_equal "12", Setting.fetch("dislike_threshold")
  end

  test "set upserts rather than duplicating keys" do
    Setting.set("dislike_threshold", 3)
    Setting.set("dislike_threshold", 7)
    assert_equal 1, Setting.where(key: "dislike_threshold").count
    assert_equal "7", Setting.fetch("dislike_threshold")
  end

  test "dislike_threshold returns an integer" do
    Setting.set("dislike_threshold", 8)
    assert_equal 8, Setting.dislike_threshold
  end

  test "key is required and unique" do
    Setting.create!(key: "foo", value: "1")
    dup = Setting.new(key: "foo", value: "2")
    assert_not dup.valid?
  end
end
