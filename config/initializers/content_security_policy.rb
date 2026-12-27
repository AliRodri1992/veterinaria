Rails.application.config.content_security_policy do |policy|
  policy.base_uri :self
  policy.object_src :none
  policy.frame_ancestors :self
  policy.form_action :self

  # Development tools (Spark, Lookbook) inject their own scripts and styles.
  unless Rails.env.development?
    policy.default_src :self
    policy.script_src :self
    policy.style_src :self
    policy.img_src :self, :data, :blob
    policy.font_src :self, :data
    policy.connect_src :self
  end
end

Rails.application.config.content_security_policy_nonce_generator = ->(_request) { SecureRandom.base64(24) }
Rails.application.config.content_security_policy_nonce_directives = %w[script-src]
