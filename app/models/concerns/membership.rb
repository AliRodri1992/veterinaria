# Administrative lifecycle for grants that may be permanently revoked.
module Membership
  extend ActiveSupport::Concern
  include MembershipLifecycle

  included do
    enum :status, { pending: 0, active: 1, suspended: 2, revoked: 3 }, validate: true
    belongs_to :granted_by, class_name: 'User', optional: true
    belongs_to :revoked_by, class_name: 'User', optional: true
    validates :revocation_reason, length: { maximum: 500 }, allow_nil: true
    validates :revoked_at, :revocation_reason, presence: true, if: :revoked?
    before_validation :stamp_revocation, if: :will_save_change_to_status?
  end

  def revoke!(actor:, reason:)
    update!(status: :revoked, revoked_by: actor, revocation_reason: reason)
  end

  private

  def stamp_revocation
    self.revoked_at = revoked? ? Time.current : nil
    return if revoked?

    self.revoked_by = nil
    self.revocation_reason = nil
  end
end
