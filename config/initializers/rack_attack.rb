Rack::Attack.cache.store = if Rails.env.test?
                             ActiveSupport::Cache::MemoryStore.new
                           elsif ENV['REDIS_URL'].present?
                             ActiveSupport::Cache::RedisCacheStore.new(url: ENV.fetch('REDIS_URL'))
                           else
                             Rails.cache
                           end
Rack::Attack.cache.prefix = "veterinaria:#{Rails.env}:throttle"

Rack::Attack.throttle('requests/ip', limit: 300, period: 1.minute) do |request|
  next if request.path == '/up' || request.path.start_with?('/assets/')

  request.env['action_dispatch.remote_ip'].to_s.presence || request.ip
end

Rack::Attack.throttled_responder = lambda do |request|
  period = request.env.fetch('rack.attack.match_data').fetch(:period)
  headers = { 'content-type' => 'application/json', 'retry-after' => period.to_s }
  [429, headers, [JSON.generate(error: 'too_many_requests')]]
end
