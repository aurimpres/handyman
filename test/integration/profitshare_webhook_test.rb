require "test_helper"

class ProfitshareWebhookTest < ActionDispatch::IntegrationTest
  setup do
    @old = ENV["PROFITSHARE_POSTBACK_TOKEN"]
    ENV["PROFITSHARE_POSTBACK_TOKEN"] = "s3cret"
  end

  teardown { ENV["PROFITSHARE_POSTBACK_TOKEN"] = @old }

  test "rejects a missing/wrong token" do
    get "/webhooks/profitshare", params: { commission_id: "c1" }
    assert_response :unauthorized
    get "/webhooks/profitshare", params: { token: "wrong", commission_id: "c1" }
    assert_response :unauthorized
    assert_equal 0, AffiliateConversion.count
  end

  test "records a conversion with a valid token" do
    assert_difference -> { AffiliateConversion.count }, 1 do
      get "/webhooks/profitshare", params: {
        token: "s3cret", commission_id: "c1", order_id: "o9",
        commission: "12.50", status: "accepted", advertiser: "eMAG.ro"
      }
    end
    assert_response :ok
    c = AffiliateConversion.last
    assert_equal "c1", c.external_id
    assert_equal "o9", c.order_id
    assert_equal 12.50, c.commission_amount.to_f
    assert_equal "accepted", c.status
  end

  test "is idempotent on repeated postbacks" do
    2.times do
      get "/webhooks/profitshare", params: { token: "s3cret", commission_id: "dup", status: "pending" }
    end
    assert_response :ok
    assert_equal 1, AffiliateConversion.where(external_id: "dup").count
  end

  test "acks even with no external id" do
    assert_no_difference -> { AffiliateConversion.count } do
      get "/webhooks/profitshare", params: { token: "s3cret", status: "accepted" }
    end
    assert_response :ok
  end
end
