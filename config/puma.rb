# -----------------------
# Puma Performance Config
# -----------------------

# THREADS: Concurrency inside each worker.
max_threads = ENV.fetch("RAILS_MAX_THREADS", 5)
threads max_threads, max_threads

# WORKERS: Multi-process parallelism (uses CPU cores).
workers ENV.fetch("WEB_CONCURRENCY", 2)

# Preload entire app before forking workers (reduces memory + speeds boot).
preload_app!

# PORT: Default = 3000
port ENV.fetch("PORT", 3000)

# ENVIRONMENT: default = development
environment ENV.fetch("RAILS_ENV", "development")

# Allow puma to be restarted by `rails restart`
plugin :tmp_restart