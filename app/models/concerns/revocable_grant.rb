# Every individual grant has a bounded parent and a recorded revocation.
module RevocableGrant
  extend ActiveSupport::Concern
  include PublicRecord
  include SoftDeletable

  included do
    audited
    belongs_to :revoked_by, class_name: 'User', optional: true
    attr_readonly :granted_by_id, :granted_at
    before_validation :stamp_grant, on: :create
    validates :granted_at, presence: true
    validates :revocation_reason, length: { maximum: 500 }, allow_nil: true
    validates :revocation_reason, :revoked_by, presence: true, if: :revoked_at?
    validates :revoked_at, comparison: { greater_than_or_equal_to: :granted_at }, allow_nil: true
    validates :revocation_reason, :revoked_by, absence: true, unless: :revoked_at?
    validate :target_identity, if: :membership
  end

  def revoke!(actor:, reason:)
    with_lock do
      update!(**revocation_attributes, revoked_by: actor, revocation_reason: reason, revoked_at: Time.current)
    end
  end

  private

  def stamp_grant
    self.granted_at ||= Time.current
  end

  def target_identity
    errors.add(:base, :invalid) if membership.deleted? || membership.user_id == granted_by_id
    first, last = membership.attributes.values_at('starts_at', 'ends_at')
    window(first, last)
  end

  def window(first, last)
    errors.add(:starts_at, :invalid) if first && (!starts_at || starts_at < first)
    errors.add(:ends_at, :invalid) if last && (!ends_at || ends_at > last)
  end
end
