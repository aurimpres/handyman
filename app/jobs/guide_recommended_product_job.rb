# Fills a guide's single curated affiliate link — an eMAG search (via Profitshare)
# for its main product. Best-effort and in the background so generation never waits.
class GuideRecommendedProductJob < ApplicationJob
  queue_as :default

  def perform(guide_id)
    return unless Profitshare.configured?

    guide = Guide.find_by(id: guide_id)
    return if guide.nil? || guide.recommended_product.blank? || guide.recommended_product_url.present?

    link = Profitshare.new.search_link(guide.recommended_product)
    guide.update(recommended_product_url: link) if link.present?
  end
end
