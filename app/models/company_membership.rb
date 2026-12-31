# A single ownership or employment relationship per clinic and user.
class CompanyMembership < ApplicationRecord
  has_many :company_membership_roles, dependent: nil
  has_many :roles, through: :company_membership_roles
  alias assignments company_membership_roles
  has_many :permission_overrides, dependent: nil
  include OrganizationRecord
  include Membership
  include MembershipValidity

  belongs_to :user
  has_many :branch_memberships, dependent: nil
  has_many :branches, through: :branch_memberships
  attr_readonly :user_id
  enum :membership_type, { owner: 0, member: 1 }, validate: true
  validates :user_id, uniqueness: { scope: :company_id }
  validates :ends_at, absence: true, if: :owner?
  validates :starts_at, comparison: { less_than_or_equal_to: -> { Time.current } },
                        if: -> { owner? && active? && starts_at }
  scope :owners, -> { effective.owner.where(user: User.active) }
  validate :retain_owner, on: :update, unless: -> { active? && owner? }
  before_destroy :protect_owner, prepend: true

  def transfer_to(successor)
    Company.transaction do
      Company.lock.find(company_id)
      validate_transfer(successor)

      company.company_memberships.lock.effective.find(successor.id).owner!
      member!
    end
  end

  private

  def validate_transfer(successor)
    lock!
    raise ArgumentError unless active? && owner? && id != successor.id
  end

  def retain_owner
    return unless membership_type_in_database == 'owner' && status_in_database == 'active'

    errors.add(:base, :invalid) if Access::Ownership.last?(company_id, user_id)
  end

  def protect_owner
    retain_owner
    throw :abort if errors.any?
  end
end
