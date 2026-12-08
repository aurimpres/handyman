require "test_helper"

class ToolAffiliateLinkJobTest < ActiveJob::TestCase
  setup do
    @old = ENV.to_h.slice("PROFITSHARE_API_KEY", "PROFITSHARE_API_USER")
    ENV["PROFITSHARE_API_KEY"]  = "testkey"
    ENV["PROFITSHARE_API_USER"] = "testuser"
    Rails.cache.clear
  end

  teardown do
    ENV["PROFITSHARE_API_KEY"]  = @old["PROFITSHARE_API_KEY"]
    ENV["PROFITSHARE_API_USER"] = @old["PROFITSHARE_API_USER"]
  end

  test "sets an affiliate link on a tool that has none" do
    stub_request(:post, %r{api\.profitshare\.ro/affiliate-links})
      .to_return(status: 200, body: { result: [ { "ps_url" => "https://l.profitshare.ro/l/42" } ] }.to_json)
    tool = Tool.create!(name: "Șurubelniță cruce", category: "generale")

    ToolAffiliateLinkJob.perform_now(tool.id)

    assert_equal "https://l.profitshare.ro/l/42", tool.reload.affiliate_url
  end

  test "leaves a tool that already has a link untouched (no API call)" do
    tool = Tool.create!(name: "Cheie franceză", category: "generale", affiliate_url: "https://l.profitshare.ro/l/1")
    ToolAffiliateLinkJob.perform_now(tool.id)
    assert_equal "https://l.profitshare.ro/l/1", tool.reload.affiliate_url
    assert_not_requested :post, %r{api\.profitshare\.ro}
  end

  test "does nothing when not configured" do
    ENV["PROFITSHARE_API_KEY"] = ""
    tool = Tool.create!(name: "Nivelă cu bulă", category: "masurare")
    ToolAffiliateLinkJob.perform_now(tool.id)
    assert_nil tool.reload.affiliate_url
  end
end
