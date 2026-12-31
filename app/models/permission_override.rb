# A single recipient, an explicit decision and a documented justification.
class PermissionOverride < ApplicationRecord
  include RevocableGrant

  TARGETS = %i[platform_membership company_membership branch_membership].freeze
  belongs_to :company, optional: true
  belongs_to :branch, optional: true
  belongs_to :granted_by, class_name: 'User'
  belongs_to :platform_membership, optional: true
  belongs_to :company_membership, optional: true
  belongs_to :branch_membership, optional: true
  attr_readonly :company_id, :branch_id, :platform_membership_id, :company_membership_id, :branch_membership_id,
                :permission_key, :effect
  enum :effect, { deny: 0, allow: 1 }, validate: true
  validates :permission_key, presence: true, length: { maximum: 150 }
  validates :reason, presence: true, length: { maximum: 500 }
  validates :ends_at, presence: true, if: :allow?
  validates :ends_at, comparison: { greater_than: :starts_at }, if: -> { starts_at && ends_at }
  TARGETS.each do |target|
    validates :permission_key, uniqueness: { scope: :"#{target}_id", conditions: -> { kept.where(revoked_at: nil) } },
                               if: -> { self[:"#{target}_id"] && !revoked_at? }
  end
  validate :single_target
  validate :applicable, if: :membership
  before_restore { throw :abort }

  scope :effective, lambda { |at = Time.current|
    where(revoked_at: nil).where('(starts_at IS NULL OR starts_at <= ?) AND (ends_at IS NULL OR ends_at > ?)', at, at)
  }

  def membership
    platform_membership || company_membership || branch_membership
  end

  private

  def single_target
    errors.add(:base, :invalid) unless [platform_membership_id, company_membership_id,
                                        branch_membership_id].compact.one?
  end

  def applicable
    scope = membership.class.name.delete_suffix('Membership').downcase
    check_tenant(membership.attributes)
    check_key(scope)
  end

  def check_tenant(parent)
    errors.add(:company, :invalid) unless company_id == parent['company_id']
    errors.add(:branch, :invalid) unless branch_id == parent['branch_id']
  end

  def check_key(scope)
    errors.add(:permission_key, :invalid) unless Authorization::Catalog.scope(permission_key).eql?(scope)
    errors.add(:effect, :invalid) if allow? && !Authorization::Catalog.delegable?(permission_key)
  end

  def revocation_attributes
    {}
  end
end
