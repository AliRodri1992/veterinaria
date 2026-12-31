# Global tutor profile independent of clinic employment.
class Guardian < ApplicationRecord
  include MembershipLifecycle

  belongs_to :user
  has_one :user_profile, through: :user
  attr_readonly :user_id
  enum :status, { pending: 0, active: 1, suspended: 2, inactive: 3 }, validate: true
  validates :user_id, uniqueness: true
  validates :deactivated_at, presence: true, if: :inactive?
  before_validation :stamp_deactivation, if: :will_save_change_to_status?

  private

  def stamp_deactivation
    self.deactivated_at = inactive? ? Time.current : nil
  end
end
