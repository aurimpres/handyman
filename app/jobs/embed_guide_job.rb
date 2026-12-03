class EmbedGuideJob < ApplicationJob
  queue_as :default

  def perform(guide_id)
    guide = Guide.find_by(id: guide_id)
    return unless guide

    guide.refresh_embedding!
  rescue => e
    Rails.logger.error "EmbedGuideJob failed for guide ##{guide_id}: #{e.class}: #{e.message}"
    raise
  end
end
