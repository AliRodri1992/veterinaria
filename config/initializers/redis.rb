# Rate limits use REDIS_URL. Kredis keeps a separate database and key prefix.
Kredis.global_namespace = "veterinaria:#{Rails.env}"
