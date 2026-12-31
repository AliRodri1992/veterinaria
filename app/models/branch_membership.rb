# Explicit access to one location within a company membership.
class BranchMembership < ApplicationRecord
  has_many :branch_membership_roles, dependent: nil
  has_many :roles, through: :branch_membership_roles
  alias assignments branch_membership_roles
  has_many :permission_overrides, dependent: nil
  include BranchRecord
  include Membership
  include MembershipValidity

  belongs_to :company_membership
  has_one :user, through: :company_membership
  delegate :user_id, to: :company_membership, allow_nil: true
  attr_readonly :company_membership_id
  validates :branch_id, uniqueness: { scope: :company_membership_id }
  validate :parent_scope, if: :company_membership

  private

  def parent_scope
    parent = company_membership
    errors.add(:company_membership, :invalid) if parent.company_id != company_id || parent.deleted?
    check_window(parent.starts_at, parent.ends_at)
  end

  def check_window(first, last)
    errors.add(:starts_at, :invalid) if first && (!starts_at || starts_at < first)
    errors.add(:ends_at, :invalid) if last && (!ends_at || ends_at > last)
  end
end
