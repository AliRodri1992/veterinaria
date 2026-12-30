# Account children follow the parent's visibility and cannot be transferred.
module PersonalRecord
  extend ActiveSupport::Concern
  include PublicRecord

  included do
    belongs_to :user
    attr_readonly :user_id
    validates :user_id, uniqueness: true
    default_scope { where(user_id: User.select(:id)) }
    before_destroy { throw :abort }
  end
end
