require "test_helper"

class ProfitshareTest < ActiveSupport::TestCase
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

  def stub_links(ps_url: "https://l.profitshare.ro/l/999")
    stub_request(:post, %r{api\.profitshare\.ro/affiliate-links})
      .to_return(status: 200, body: { result: [ { "ps_url" => ps_url, "final_url" => "x" } ] }.to_json)
  end

  test "configured? reflects env" do
    assert Profitshare.configured?
    ENV["PROFITSHARE_API_KEY"] = ""
    assert_not Profitshare.configured?
  end

  test "affiliate_link converts a product url and sends auth headers" do
    stub_links
    link = Profitshare.new.affiliate_link("https://www.emag.ro/p")
    assert_equal "https://l.profitshare.ro/l/999", link
    assert_requested :post, %r{api\.profitshare\.ro/affiliate-links} do |req|
      req.headers["X-Ps-Auth"].present? && req.headers["X-Ps-Client"] == "testuser" && req.headers["Date"].present?
    end
  end

  test "already-affiliate urls pass through without an API call" do
    link = Profitshare.new.affiliate_link("https://l.profitshare.ro/l/5")
    assert_equal "https://l.profitshare.ro/l/5", link
    assert_not_requested :post, %r{api\.profitshare\.ro}
  end

  test "search_link builds an eMAG search url and converts it" do
    stub_links(ps_url: "https://l.profitshare.ro/l/777")
    assert_equal "https://l.profitshare.ro/l/777", Profitshare.new.search_link("robinet coltar")
    assert_requested :post, %r{api\.profitshare\.ro/affiliate-links}
  end

  test "blank input returns nil" do
    assert_nil Profitshare.new.search_link("")
    assert_nil Profitshare.new.affiliate_link(nil)
  end

  test "api error returns nil, never raises" do
    stub_request(:post, %r{api\.profitshare\.ro/affiliate-links})
      .to_return(status: 200, body: { error: { message: "nope" } }.to_json)
    assert_nil Profitshare.new.affiliate_link("https://www.emag.ro/p")
  end
end
