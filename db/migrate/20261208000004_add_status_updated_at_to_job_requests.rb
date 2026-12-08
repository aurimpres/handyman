class AddStatusUpdatedAtToJobRequests < ActiveRecord::Migration[8.1]
  def change
    add_column :job_requests, :status_updated_at, :datetime
  end
end
