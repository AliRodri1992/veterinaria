SecureHeaders::Configuration.default do |config|
  config.x_frame_options = 'SAMEORIGIN'
  config.x_content_type_options = 'nosniff'
  config.referrer_policy = %w[strict-origin-when-cross-origin]
  # Rails SSL middleware sets HSTS only on HTTPS responses.
  config.hsts = SecureHeaders::OPT_OUT
  # Rails owns the CSP and generates the import map nonce.
  config.csp = SecureHeaders::OPT_OUT
end
