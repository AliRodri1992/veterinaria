# Central limits for global accounts, independent of clinic preferences.
module IdentityPolicy
  LIMITS = Rails.application.config_for(:security).freeze
  DIGEST = /\A[0-9a-f]{64}\z/

  def self.limit(key)
    LIMITS.fetch(key)
  end
end
