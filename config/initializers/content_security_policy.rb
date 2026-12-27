Rails.application.config.content_security_policy do |policy|
  policy.base_uri :self
  policy.object_src :none
  policy.frame_ancestors :self
end
