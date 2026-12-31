# Explicit branch assignment, valid only through its own membership.
class BranchMembershipRole < ApplicationRecord
  include BranchRecord
  include RoleAssignment

  belongs_to :branch_membership
  attr_readonly :branch_membership_id
  validates :role_id, uniqueness: { scope: :branch_membership_id }
  validates :scope_type, inclusion: { in: [2] }
  alias membership branch_membership

  validate :tenant_matches, if: :membership

  private

  def tenant_matches
    errors.add(:branch_membership, :invalid) unless membership.company_id == company_id
    errors.add(:branch, :invalid) unless membership.branch_id == branch_id
  end
end
