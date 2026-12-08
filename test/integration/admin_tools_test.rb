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

  test "pasting a product url converts it to a profitshare link when configured" do
    ENV["PROFITSHARE_API_KEY"]  = "testkey"
    ENV["PROFITSHARE_API_USER"] = "testuser"
    Rails.cache.clear
    stub_request(:post, %r{api\.profitshare\.ro/affiliate-links})
      .to_return(status: 200, body: { result: [ { "ps_url" => "https://l.profitshare.ro/l/55" } ] }.to_json)

    sign_in_as @admin
    patch admin_tool_path(@tool), params: { tool: { affiliate_url: "https://www.emag.ro/p/xyz" } }

    assert_redirected_to admin_tools_path
    assert_equal "https://l.profitshare.ro/l/55", @tool.reload.affiliate_url
  ensure
    ENV["PROFITSHARE_API_KEY"] = nil
    ENV["PROFITSHARE_API_USER"] = nil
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

  test "a guide renders its recommended-product affiliate link with disclosure" do
    guide = Guide.create!(title: "Lumini solare", slug: "lumini-#{SecureRandom.hex(3)}",
                          category: "gradina", difficulty: "incepator", estimated_time: 20,
                          description: "Test", recommended_product: "lămpi solare de grădină",
                          recommended_product_url: "https://l.profitshare.ro/l/900")
    guide.steps.create!(position: 1, title: "Pas", instruction: "Fă ceva.")

    get guide_path(guide)
    assert_response :success
    assert_select "a[rel~=sponsored][href=?]", "https://l.profitshare.ro/l/900"
    assert_match "Produs recomandat", response.body
    assert_match "linkuri către produse sunt afiliate", response.body
  end

  test "a guide shows at most two affiliate links even with more linked tools" do
    guide = Guide.create!(title: "Grădină test", slug: "gradina-#{SecureRandom.hex(3)}",
                          category: "gradina", difficulty: "incepator", estimated_time: 20,
                          description: "Test")
    guide.steps.create!(position: 1, title: "Pas", instruction: "Fă ceva.")
    3.times do |i|
      tool = Tool.create!(name: "Unealtă #{i}", category: "generale",
                          affiliate_url: "https://l.profitshare.ro/l/#{i}")
      guide.guide_tools.create!(tool: tool, quantity: 1, required: true)
    end

    get guide_path(guide)
    assert_response :success
    assert_select "a[rel~=sponsored]", 2
  end
end
