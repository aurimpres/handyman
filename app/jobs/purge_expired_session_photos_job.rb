# Deletes repair-session photos past their purge_at (set to 7 days at creation).
# Scheduled daily via config/recurring.yml. Keeps "temporary" photos temporary
# (data retention) and bounds storage growth.
class PurgeExpiredSessionPhotosJob < ApplicationJob
  queue_as :default

  def perform
    SessionPhoto.expired.find_each(&:destroy)
  end
end
