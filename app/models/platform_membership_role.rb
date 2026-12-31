# Explicit platform assignment, valid only through its own membership.
class PlatformMembershipRole < ApplicationRecord
  include RoleAssignment

  belongs_to :platform_membership
  attr_readonly :platform_membership_id
  validates :role_id, uniqueness: { scope: :platform_membership_id }
  validates :scope_type, inclusion: { in: [0] }
  alias membership platform_membership

  validate :check_authority, if: :super_role?
  validates :starts_at, :ends_at, absence: true, if: :super_role?
  validate :protect_admin, on: :update, unless: :active?
  before_destroy :retain_admin, prepend: true

  def super_role?
    role&.code == 'super_admin'
  end

  private

  def check_authority
    return unless active? && will_save_change_to_status?
    return if initial_grant?
    return if granted_by&.super_admin?

    errors.add(:granted_by, :invalid)
  end

  def initial_grant?
    Audited.store[:audited_user] == 'platform:bootstrap' && new_record? &&
      !PlatformMembershipRole.with_deleted.exists?(role_id:)
  end

  def protect_admin
    return unless super_role? && status_in_database == 'active'

    errors.add(:base, :invalid) if Authorization::Administrators.last?(platform_membership_id)
  end

  def retain_admin
    protect_admin
    throw :abort if errors.any?
  end
end
