class CreateSolidQueueAndCacheTables < ActiveRecord::Migration[8.1]
  def up
    load Rails.root.join("db/queue_schema.rb")
    load Rails.root.join("db/cache_schema.rb")
  end

  def down
    tables = %w[
      solid_queue_blocked_executions solid_queue_claimed_executions
      solid_queue_failed_executions solid_queue_jobs solid_queue_pauses
      solid_queue_processes solid_queue_ready_executions
      solid_queue_recurring_executions solid_queue_recurring_tasks
      solid_queue_semaphores solid_cache_entries
    ]
    tables.each { |t| drop_table t, if_exists: true }
  end
end
