# Internal platform access independent of clinical permissions.
class PlatformMembership < ApplicationRecord
  validate :retain_administrator, on: :update, unless: :active?
  before_destroy :prevent_last_removal, prepend: true

  def retain_administrator
    errors.add(:base, :invalid) if Authorization::Administrators.last?(id)
  end

  def prevent_last_removal
    retain_administrator
    throw :abort if errors.any?
  end

  has_many :platform_membership_roles, dependent: nil
  has_many :roles, through: :platform_membership_roles
  alias assignments platform_membership_roles
  has_many :permission_overrides, dependent: nil
  include Membership

  belongs_to :user
  attr_readonly :user_id
  validates :user_id, uniqueness: true
  validates :granted_by_id, comparison: { other_than: :user_id }, allow_nil: true
end
