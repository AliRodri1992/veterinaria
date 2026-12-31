# A personal account cannot withdraw the last administrative identity.
module PlatformIdentity
  extend ActiveSupport::Concern

  included do
    validate :retain_administrator, on: :update, if: :will_save_change_to_status?
  end

  def super_admin?
    Authorization::Administrators.includes_user?(id)
  end

  def retain_administrator
    return if active?

    membership_id = PlatformMembership.active.where(user_id: id).pick(:id)
    errors.add(:status, :invalid) if membership_id && Authorization::Administrators.last?(membership_id)
  end
end
