# The composite role FK covers scope and the global or company namespace.
module RoleAssignment
  extend ActiveSupport::Concern
  include RevocableGrant
  include MembershipValidity

  included do
    belongs_to :role
    belongs_to :granted_by, class_name: 'User', optional: true
    attr_readonly :role_id, :tenant_key, :scope_type
    enum :status, { pending: 0, active: 1, revoked: 2 }, validate: true
    before_validation :select_tenant, on: :create, if: :role
    validate :compatible_role, if: :role
    validates :revoked_at, presence: true, if: :revoked?
    validates :revoked_at, absence: true, unless: :revoked?
    before_restore :restore_pending, prepend: true
    after_restore :save!
    scope :live, -> { effective.where(role_id: Role.active.select(:id)) }
  end

  private

  def select_tenant
    self.tenant_key = role.company_id.to_i
  end

  def compatible_role
    valid = (role.active? || !active?) && role.code != 'company_owner' &&
            Role.scope_types[role.scope_type] == scope_type && valid_tenant?
    errors.add(:role, :invalid) unless valid
  end

  def valid_tenant?
    tenant_key.zero? || self[:company_id] == tenant_key
  end

  def restore_pending
    assign_attributes(status: :pending, revoked_at: nil, revoked_by: nil, revocation_reason: nil)
  end

  def revocation_attributes
    { status: :revoked }
  end
end
