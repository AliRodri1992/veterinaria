SecureHeaders::Configuration.default do |config|
  config.x_frame_options = 'SAMEORIGIN'
  config.x_content_type_options = 'nosniff'
  config.referrer_policy = %w[strict-origin-when-cross-origin]
  config.hsts = Rails.env.local? ? SecureHeaders::OPT_OUT : 'max-age=31536000'
  # Rails owns CSP so that the import map and inline chart scripts keep working.
  config.csp = SecureHeaders::OPT_OUT
end
