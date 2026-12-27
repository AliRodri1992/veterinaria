# Sidekiq uses REDIS_URL. Kredis owns a separate database and key prefix.
Kredis.global_namespace = "veterinaria:#{Rails.env}"
