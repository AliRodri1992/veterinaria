# Absence means this role grants nothing for the key.
class RolePermission < ApplicationRecord
  include PublicRecord

  audited associated_with: :role

  belongs_to :role
  belongs_to :granted_by, class_name: 'User', optional: true
  attr_readonly :role_id, :permission_key
  validates :permission_key, presence: true, length: { maximum: 150 }, uniqueness: { scope: :role_id }
  validate :applicable, if: :role
  before_destroy :protect_system_grants

  private

  def applicable
    registry = Authorization::Catalog
    if registry.scope(permission_key) == role.scope_type && (role.system_role? || registry.delegable?(permission_key))
      return
    end

    errors.add(:permission_key, :invalid)
  end

  def protect_system_grants
    throw :abort if role.system_role?
  end
end
