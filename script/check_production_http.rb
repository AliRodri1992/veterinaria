client = Rack::MockRequest.new(Rails.application)
host = 'security.invalid'
redirect = client.get("http://#{host}/login", 'HTTP_HOST' => host)
abort 'Expected HTTPS redirect' unless redirect.redirect? && redirect['location'] == "https://#{host}/login"
blocked = client.get('https://unknown.invalid/up', 'HTTP_HOST' => 'unknown.invalid')
abort 'Untrusted host accepted' unless blocked.status == 403

health = client.get("https://#{host}/up", 'HTTP_HOST' => host)
abort 'Health endpoint unavailable' unless health.ok?
abort 'Missing HSTS' unless health['strict-transport-security'].to_s.include?('max-age=')

options = Rails.application.config.session_options
abort 'Unsafe session cookies' unless options[:secure] && options[:httponly] && options[:same_site] == :lax

puts 'Production host, HTTPS and HSTS checks passed'

# Test uses an in-memory adapter. Check the actual deployment adapters at production boot.
[AccountLinkJob, IdentityRetentionJob, WaitlistMailer.delivery_job].each do |job|
  abort "Unexpected queue adapter for #{job}" unless job.queue_adapter_name == 'solid_queue'
end
puts 'Production jobs use Solid Queue'
