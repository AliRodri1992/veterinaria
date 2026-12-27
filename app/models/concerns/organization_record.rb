# The tenant never comes from the public owner tuple.
module OrganizationRecord
  extend ActiveSupport::Concern
  include PublicRecord

  included do
    belongs_to :company
    attr_readonly :company_id
    validate { errors.add(:company, :invalid) if company&.deleted? }
    validates :company_id, comparison: { equal_to: :company_id_in_database }, on: :update
  end
end
