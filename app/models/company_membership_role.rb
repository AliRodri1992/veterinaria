# Explicit company assignment, valid only through its own membership.
class CompanyMembershipRole < ApplicationRecord
  include OrganizationRecord
  include RoleAssignment

  belongs_to :company_membership
  attr_readonly :company_membership_id
  validates :role_id, uniqueness: { scope: :company_membership_id }
  validates :scope_type, inclusion: { in: [1] }
  alias membership company_membership

  validate :tenant_matches, if: :membership

  private

  def tenant_matches
    errors.add(:company_membership, :invalid) unless membership.company_id == company_id
  end
end
