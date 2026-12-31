# Shared activation and suspension rules for all workspace grants.
module MembershipLifecycle
  extend ActiveSupport::Concern
  include PublicRecord
  include SoftDeletable

  included do
    belongs_to :suspended_by, class_name: 'User', optional: true
    validates :suspension_reason, length: { maximum: 500 }, allow_nil: true
    validates :suspended_at, :suspension_reason, presence: true, if: :suspended?
    validates :activated_at, presence: true, if: :active?
    before_validation :stamp_status, if: :will_save_change_to_status?
    validate :eligible_identity, if: :active?
    before_restore :restore_pending, prepend: true
    after_restore :save!
    after_save :refresh_access
    after_destroy :refresh_access
  end

  def suspend!(actor:, reason:)
    update!(status: :suspended, suspended_by: actor, suspension_reason: reason)
  end

  private

  def eligible_identity
    errors.add(:user, :invalid) unless user&.active? && user.kept? && user.email_verified_at
  end

  def stamp_status
    now = Time.current
    self.activated_at = now if active?
    self.suspended_at = suspended? ? now : nil
    clear_suspension
  end

  def clear_suspension
    return if suspended?

    self.suspended_by = nil
    self.suspension_reason = nil
  end

  def restore_pending
    self.status = :pending
  end

  def refresh_access
    Access::Invalidator.call(user_id) if user_id
  end
end
