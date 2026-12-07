# Fans out a "new guide" email to every user opted in to site updates. Triggered
# when a requested guide is published. The requester (except_user_id) is skipped
# because they already get the personal "your guide is ready" email.
class GuideBroadcastJob < ApplicationJob
  queue_as :default

  def perform(guide_id, except_user_id: nil)
    guide = Guide.find_by(id: guide_id)
    return unless guide

    recipients = User.notifiable_updates
    recipients = recipients.where.not(id: except_user_id) if except_user_id
    recipients.find_each do |user|
      SiteUpdateMailer.new_guide(user, guide).deliver_later
    end
  end
end
