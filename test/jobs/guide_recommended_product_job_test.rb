require "test_helper"

class GuideRecommendedProductJobTest < ActiveJob::TestCase
  setup do
    ENV["PROFITSHARE_API_KEY"]  = "testkey"
    ENV["PROFITSHARE_API_USER"] = "testuser"
    Rails.cache.clear
  end

  teardown do
    ENV["PROFITSHARE_API_KEY"]  = nil
    ENV["PROFITSHARE_API_USER"] = nil
  end

  def guide(attrs = {})
    Guide.create!({ title: "Ghid grădină", slug: "g-#{SecureRandom.hex(3)}", category: "gradina",
                    difficulty: "incepator", estimated_time: 20, description: "x" }.merge(attrs))
  end

  test "fills the recommended product link via a profitshare search" do
    stub_request(:post, %r{api\.profitshare\.ro/affiliate-links})
      .to_return(status: 200, body: { result: [ { "ps_url" => "https://l.profitshare.ro/l/900" } ] }.to_json)
    g = guide(recommended_product: "lămpi solare de grădină")

    GuideRecommendedProductJob.perform_now(g.id)

    assert_equal "https://l.profitshare.ro/l/900", g.reload.recommended_product_url
  end

  test "does nothing without a product term or when already set" do
    GuideRecommendedProductJob.perform_now(guide(recommended_product: nil).id)
    g = guide(recommended_product: "x", recommended_product_url: "https://l.profitshare.ro/l/1")
    GuideRecommendedProductJob.perform_now(g.id)
    assert_equal "https://l.profitshare.ro/l/1", g.reload.recommended_product_url
    assert_not_requested :post, %r{api\.profitshare\.ro}
  end
end
