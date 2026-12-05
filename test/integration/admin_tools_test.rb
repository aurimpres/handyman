require "test_helper"

class AdminToolsTest < ActionDispatch::IntegrationTest
  setup do
    @admin = User.create!(email_address: "admin-tools@example.com", password: "password123", admin: true)
    @user  = User.create!(email_address: "plain@example.com",       password: "password123", admin: false)
    @tool  = Tool.create!(name: "Șurubelniță test", category: "generale")
  end

  test "non-admin cannot access tools admin" do
    sign_in_as @user
    get admin_tools_path
    assert_redirected_to root_path
  end

  test "admin lists and edits tools" do
    sign_in_as @admin
    get admin_tools_path
    assert_response :success

    get edit_admin_tool_path(@tool)
    assert_response :success
  end

  test "admin sets an affiliate url" do
    sign_in_as @admin
    patch admin_tool_path(@tool), params: { tool: { affiliate_url: "https://shop.example.com/p/1" } }
    assert_redirected_to admin_tools_path
    assert_equal "https://shop.example.com/p/1", @tool.reload.affiliate_url
  end

  test "rejects a malformed affiliate url" do
    sign_in_as @admin
    patch admin_tool_path(@tool), params: { tool: { affiliate_url: "not-a-url" } }
    assert_response :unprocessable_entity
    assert_nil @tool.reload.affiliate_url
  end

  test "guide page renders an affiliate tool as a sponsored link with disclosure" do
    guide = Guide.create!(title: "Montaj test", slug: "montaj-#{SecureRandom.hex(3)}",
                          category: "altele", difficulty: "incepator", estimated_time: 15,
                          description: "Test")
    guide.steps.create!(position: 1, title: "Pas", instruction: "Fă ceva.")
    @tool.update!(affiliate_url: "https://shop.example.com/surubelnita")
    guide.guide_tools.create!(tool: @tool, quantity: 1, required: true)

    get guide_path(guide)
    assert_response :success
    assert_select "a[rel~=sponsored][href=?]", "https://shop.example.com/surubelnita"
    assert_match "linkuri către produse sunt afiliate", response.body
  end
end
