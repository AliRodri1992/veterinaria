# The current digest lives only on the account. Archive the replaced value atomically.
module AccountPassword
  extend ActiveSupport::Concern

  included do
    has_secure_password reset_token: false

    validates :password_digest, presence: true, length: { maximum: 255 }
    validates :password_confirmation, presence: true, if: :will_save_change_to_password_digest?
    validates :password, length: { minimum: IdentityPolicy.limit(:minimum_length) }, allow_nil: true
    validate :password_policy, if: :will_save_change_to_password_digest?
    before_update :archive_password, if: :will_save_change_to_password_digest?
  end

  def replace_password(value, confirmation, reason: :user_change)
    with_lock do
      raise ActiveRecord::RecordInvalid, self if value.blank? || confirmation.blank?

      @change_reason = reason
      update!(password: value, password_confirmation: confirmation)
    end
  ensure
    @change_reason = nil
  end

  private

  def password_policy
    errors.add(:password, :invalid) if password.blank? || Authentication::PasswordPolicy.blocked?(password)
    return unless persisted? && errors.empty?

    errors.add(:password, :taken) if reused_password?
  end

  def reused_password?
    BCrypt::Password.new(password_digest_in_database).is_password?(password) ||
      password_histories.newest.limit(IdentityPolicy.limit(:history_size)).any? { |history| history.matches?(password) }
  end

  def archive_password
    reason = @change_reason || :user_change
    store_history(reason)
    reset_failures
    invalidate_access(reason == :password_reset ? :password_reset : :password_changed)
  end

  def reset_failures
    self.password_changed_at = Time.current
    self.locked_until = nil
    self.failed_login_attempts = 0
    self.failed_login_window_started_at = nil
  end

  def store_history(reason)
    password_histories.create!(password_digest: password_digest_in_database, change_reason: reason)
    password_histories.newest.offset(IdentityPolicy.limit(:history_size)).delete_all
  end
end
