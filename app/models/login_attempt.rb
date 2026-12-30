# Append-only outcomes. Retention can remove a session without losing the event.
class LoginAttempt < ApplicationRecord
  belongs_to :user, optional: true
  belongs_to :session, optional: true
  enum :authentication_method, { password: 0 }, prefix: true, validate: true
  enum :result, { failed: 0, successful: 1, blocked: 2, rate_limited: 3 }, validate: true
  enum :failure_reason, { invalid_credentials: 0, unknown_account: 1, unverified_email: 2, account_locked: 3,
                          account_suspended: 4, account_inactive: 5, account_deleted: 6, too_many_attempts: 7,
                          security_policy: 8 }, prefix: true, validate: { allow_nil: true }
  validates :user_agent, length: { maximum: 512 }, allow_nil: true
  validates :request_id, length: { maximum: 64 }, allow_nil: true
  validates :identifier_digest, presence: true, length: { is: 64 }, format: { with: IdentityPolicy::DIGEST }
  validates :session_id, uniqueness: true, allow_nil: true
  validates :session, :user, presence: true, if: :successful?, on: :create
  validates :session_id, absence: true, unless: :successful?
  validates :failure_reason, presence: true, unless: :successful?
  validates :failure_reason, absence: true, if: :successful?
  validate { errors.add(:session, :invalid) if session && session.user_id != user_id }

  def readonly?
    persisted?
  end

  def self.fingerprint(identifier)
    key = Rails.application.key_generator.generate_key('pawcare/login-attempts/v1', 32)
    OpenSSL::HMAC.hexdigest('SHA256', key, identifier.strip.downcase)
  end
end
