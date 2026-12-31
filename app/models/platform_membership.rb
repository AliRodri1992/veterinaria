# Internal platform access independent of clinical permissions.
class PlatformMembership < ApplicationRecord
  include Membership

  belongs_to :user
  attr_readonly :user_id
  validates :user_id, uniqueness: true
  validates :granted_by_id, comparison: { other_than: :user_id }, allow_nil: true
end
