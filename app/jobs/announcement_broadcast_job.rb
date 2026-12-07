# Fans out an admin-composed announcement to every user opted in to site updates.
class AnnouncementBroadcastJob < ApplicationJob
  queue_as :default

  def perform(subject, body)
    User.notifiable_updates.find_each do |user|
      SiteUpdateMailer.announcement(user, subject, body).deliver_later
    end
  end
end
