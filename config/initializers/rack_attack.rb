require_relative '../../lib/request_limits'

Rack::Attack.cache.store = RequestLimits.store
Rack::Attack.cache.prefix = "veterinaria:#{Rails.env}:throttle"
Rack::Attack.cache.prefix += ":#{SecureRandom.hex(8)}" if Rails.env.test?

Rack::Attack.throttle('requests/ip', limit: 300, period: 1.minute) do |request|
  next if request.path == '/up' || request.path.start_with?('/assets/')

  RequestLimits.client(request)
end

RequestLimits::RULES.each do |name, (pattern, limit, period)|
  Rack::Attack.throttle("#{name}/ip", limit: limit, period: period) do |request|
    RequestLimits.client(request) if RequestLimits.match?(request, name, pattern)
  end
end

Rack::Attack.throttled_responder = lambda do |request|
  data = request.env.fetch('rack.attack.match_data')
  period = data.fetch(:period).to_i
  remaining = period - (Time.now.to_i % period)
  headers = { 'content-type' => 'application/json', 'retry-after' => remaining.to_s, 'cache-control' => 'no-store' }
  if request.get_header('HTTP_ACCEPT').to_s.include?('text/html') && !request.path.start_with?('/api/')
    headers['content-type'] = 'text/html; charset=utf-8'
    headers['referrer-policy'] = 'no-referrer'
    body = ApplicationController.render(template: 'authentication/limited', layout: false, locals: { remaining: })
  else
    body = JSON.generate(error: 'too_many_requests')
  end
  [429, headers, [body]]
end
