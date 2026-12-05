require "test_helper"

class SearchesTest < ActionDispatch::IntegrationTest
  test "rejects an invalid image before calling AI" do
    file = fixture_file_upload("sample.png", "text/plain") # disallowed type
    post "/search", params: { query: "x", image: file }
    assert_response :unprocessable_entity
    assert_match "invalidă", JSON.parse(response.body)["error"]
  end

  test "requires a query or an image" do
    post "/search", params: {}
    assert_response :unprocessable_entity
  end
end
