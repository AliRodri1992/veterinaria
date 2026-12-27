# Composite database keys also enforce this check outside Active Record.
module BranchRecord
  extend ActiveSupport::Concern
  include OrganizationRecord

  included do
    belongs_to :branch
    attr_readonly :branch_id
    validate :branch_ownership
  end

  private

  def branch_ownership
    errors.add(:branch, :invalid) if branch && (branch.company_id != company_id || branch.deleted?)
  end
end
