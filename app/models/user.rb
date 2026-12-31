# Global identity. No company, branch or role grants are stored on this model.
class User < ApplicationRecord
  include PlatformIdentity

  has_one :platform_membership, dependent: nil
  has_one :guardian, dependent: nil
  has_many :company_memberships, dependent: nil
  has_many :companies, through: :company_memberships
  has_many :branch_memberships, through: :company_memberships
  has_many :branches, through: :branch_memberships

  validate :preserve_ownership, on: :update, if: :will_save_change_to_status?

  def preserve_ownership
    errors.add(:status, :invalid) if !active? && Access::Ownership.required?(self)
  end

  include PublicRecord
  include SoftDeletable
  include AccountPassword

  has_one :user_profile, inverse_of: :user, autosave: true, dependent: nil
  has_one :user_setting, inverse_of: :user, autosave: true, dependent: nil
  has_many :sessions, dependent: nil
  has_many :revoked_sessions, class_name: 'Session', foreign_key: :revoked_by_id, inverse_of: :revoked_by,
                              dependent: nil
  has_many :login_attempts, dependent: nil
  has_many :password_histories, dependent: nil

  enum :status, { pending: 0, active: 1, suspended: 2, inactive: 3 }, validate: true
  normalizes :email, :pending_email, with: ->(email) { email.strip.downcase.presence }
  validates :email, presence: true, uniqueness: { case_sensitive: false }
  validates :email, :pending_email, 'valid_email_2/email': true, length: { maximum: 254 }, allow_nil: true
  validates :pending_email, comparison: { other_than: :email }, allow_nil: true
  validate :reserved_email, if: :will_save_change_to_email?
  validates :user_profile, presence: true, on: :create
  validates :email_verified_at, presence: true, if: :active?
  validates :suspension_reason, presence: true, if: :suspended?
  validates :failed_login_attempts, :password_reset_version, :verification_version,
            numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  before_validation :ensure_settings, on: :create
  before_save :transition, if: :will_save_change_to_status?
  before_update -> { invalidate_access(:email_changed) }, if: :will_save_change_to_email?
  before_destroy :retire_account

  generates_token_for(:verification, expires_in: IdentityPolicy.limit(:verification_hours).hours) do
    verification_version
  end
  generates_token_for(:email_change, expires_in: IdentityPolicy.limit(:email_change_minutes).minutes) do
    verification_version
  end
  generates_token_for(:recovery, expires_in: IdentityPolicy.limit(:reset_minutes).minutes) { password_reset_version }

  scope :identified_by, ->(email) { where('lower(email) = ?', email.strip.downcase) }

  def valid_password?(candidate)
    candidate.bytesize <= 72 && authenticate(candidate)
  end

  def kept?
    !deleted?
  end

  def locked?
    locked_until.present? && locked_until.future?
  end

  def revoke_sessions(reason, actor: nil)
    sessions.unrevoked.find_each { |session| session.revoke(reason, actor:) }
  end

  def record_failure
    reset_window if window_expired?
    self.failed_login_attempts += 1
    self.last_failed_login_at = Time.current
    if failed_login_attempts >= IdentityPolicy.limit(:maximum_failures)
      self.locked_until = IdentityPolicy.limit(:lock_minutes).minutes.from_now
    end
    save!
  end

  private

  def reserved_email
    errors.add(:email, :taken) if User.only_deleted.where.not(id:).exists?(email:)
  end

  def window_expired?
    cutoff = IdentityPolicy.limit(:observation_minutes).minutes.ago
    !failed_login_window_started_at || failed_login_window_started_at <= cutoff
  end

  def reset_window
    self.failed_login_window_started_at = Time.current
    self.failed_login_attempts = 0
  end

  def ensure_settings
    build_user_setting unless user_setting
  end

  def transition
    now = Time.current
    self.activated_at ||= now if active?
    self.suspended_at = suspended? ? now : nil
    invalidate_access(:account_suspended) if persisted? && !active?
  end

  def invalidate_access(reason)
    self.verification_version += 1
    self.password_reset_version += 1
    self.pending_email = nil
    revoke_sessions(reason)
  end

  def retire_account
    invalidate_access(:account_deleted)
    update!(status: :inactive)
  end
end
