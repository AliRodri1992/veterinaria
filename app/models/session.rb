# The random bearer secret is returned once. Only its digest is persisted.
class Session < ApplicationRecord
  include PortalContext

  belongs_to :current_company, class_name: 'Company', optional: true
  belongs_to :current_branch, class_name: 'Branch', optional: true
  enum :current_portal, Access::Directory::PORTALS, prefix: true, validate: { allow_nil: true }
  validate :check_context, if: :changing_context?

  def permits_dashboard?(area)
    current_portal.eql?(area) && authorized_context?
  end

  def context_version
    "#{public_id}:#{context_changed_at&.iso8601(6)}"
  end

  def access_context
    Access::Context.new(current_portal, current_company_id, current_branch_id)
  end

  def changing_context?
    will_save_change_to_current_portal? || will_save_change_to_current_company_id? ||
      will_save_change_to_current_branch_id?
  end

  def clear_context
    update!(current_portal: nil, current_company_id: nil, current_branch_id: nil)
  end

  before_validation :stamp_context, if: :changing_context?

  def stamp_context
    errors.add(:base, :invalid) unless persisted? && state == :active
    self.context_changed_at = Time.current
  end

  include PublicRecord

  belongs_to :user
  belongs_to :revoked_by, class_name: 'User', optional: true, inverse_of: :revoked_sessions
  has_one :login_attempt, dependent: nil
  attr_readonly :user_id, :authenticated_at, :token_digest, :expires_at, :remember_me

  enum :device_type, { unknown: 0, desktop: 1, mobile: 2, tablet: 3, other: 4 }, prefix: true, validate: true
  enum :revocation_reason, { logout: 0, logout_all: 1, password_changed: 2, password_reset: 3, account_suspended: 4,
                             account_deleted: 5, administrator: 6, security_incident: 7, session_limit: 8,
                             email_changed: 9 }, prefix: true, validate: { allow_nil: true }
  validates :token_digest, presence: true, uniqueness: true, format: { with: IdentityPolicy::DIGEST }, length: { is: 64 }
  validates :browser, :operating_system, length: { maximum: 100 }, allow_nil: true
  validates :device_name, length: { maximum: 150 }, allow_nil: true
  validates :user_agent, length: { maximum: 512 }, allow_nil: true
  validates :authenticated_at, :last_activity_at, :expires_at, :idle_expires_at, presence: true
  validates :last_activity_at, comparison: { greater_than_or_equal_to: :authenticated_at }
  validates :idle_expires_at, comparison: { greater_than: :last_activity_at, less_than_or_equal_to: :expires_at }
  validates :revocation_reason, presence: true, if: :revoked_at?
  validates :revocation_reason, :revoked_by_id, absence: true, unless: :revoked_at?
  validate(on: :create) { errors.add(:user, :invalid) unless user&.active? && user.kept? }

  scope :unrevoked, -> { where(revoked_at: nil) }
  scope :live, -> { unrevoked.where('expires_at > ? AND idle_expires_at > ?', Time.current, Time.current) }

  def state(at: Time.current)
    return :revoked if revoked_at?
    return :expired if at >= expires_at
    return :idle_expired if at >= idle_expires_at

    :active
  end

  def readonly?
    revoked_at_in_database.present?
  end

  def revoke(reason, actor: nil)
    with_lock do
      update!(revoked_at: Time.current, revocation_reason: reason, revoked_by: actor) unless revoked_at?
    end
  end

  def cookie_expiration
    expires_at if remember_me?
  end

  def recent?
    authenticated_at > IdentityPolicy.limit(:reauthentication_minutes).minutes.ago
  end
end
