require "test_helper"

class LandingAndNoticeTest < ActionDispatch::IntegrationTest
  test "landing shows the inviting hero and how-it-works strip" do
    get root_path
    assert_response :success
    assert_match "Dreg orice în casă", response.body
    assert_match "Descrie problema", response.body
    assert_match "Primești pașii", response.body
  end

  test "construction banner appears only when SITE_NOTICE is set" do
    original = ENV.delete("SITE_NOTICE") # ignore any ambient value (set for local dev)

    get root_path
    assert_no_match "🚧", response.body

    ENV["SITE_NOTICE"] = "Site în construcție — revenim curând."
    get root_path
    assert_match "Site în construcție — revenim curând.", response.body
    assert_match "🚧", response.body
  ensure
    original ? ENV["SITE_NOTICE"] = original : ENV.delete("SITE_NOTICE")
  end
end
