# Half-open validity window evaluated at request time.
module MembershipValidity
  extend ActiveSupport::Concern

  included do
    validates :ends_at, comparison: { greater_than: :starts_at }, if: -> { starts_at && ends_at }
    scope :effective, lambda { |at = Time.current|
      active.where(arel_table[:starts_at].lteq(at).or(arel_table[:starts_at].eq(nil)))
            .where(arel_table[:ends_at].gt(at).or(arel_table[:ends_at].eq(nil)))
    }
  end
end
