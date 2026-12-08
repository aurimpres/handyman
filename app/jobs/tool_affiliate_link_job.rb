# Best-effort: give a tool an eMAG-search affiliate link (via Profitshare) so guide
# material lists monetize. Enqueued from GuideGenerator for tools without a link.
# Runs in the background so guide generation never slows or fails.
class ToolAffiliateLinkJob < ApplicationJob
  queue_as :default

  def perform(tool_id)
    return unless Profitshare.configured?

    tool = Tool.find_by(id: tool_id)
    return if tool.nil? || tool.affiliate_url.present?

    link = Profitshare.new.search_link(tool.name)
    tool.update(affiliate_url: link) if link.present?
  end
end
