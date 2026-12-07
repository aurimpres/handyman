max_threads_count = ENV.fetch("RAILS_MAX_THREADS", 5)
min_threads_count = ENV.fetch("RAILS_MIN_THREADS") { max_threads_count }
threads min_threads_count, max_threads_count

worker_timeout 3600 if ENV.fetch("RAILS_ENV", "development") == "development"

port ENV.fetch("PORT", 3000)

environment ENV.fetch("RAILS_ENV", "development")

pidfile ENV.fetch("PIDFILE", "tmp/pids/server.pid")

workers ENV.fetch("WEB_CONCURRENCY", 2)

preload_app!

plugin :tmp_restart

# Run the Solid Queue supervisor (worker + dispatcher + scheduler) inside Puma so
# background jobs and recurring tasks are processed without a separate worker
# container. Enabled via SOLID_QUEUE_IN_PUMA in the compose files.
plugin :solid_queue if ENV["SOLID_QUEUE_IN_PUMA"]
