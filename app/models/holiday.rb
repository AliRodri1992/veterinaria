# One local-date exception per owner and service.
class Holiday < ApplicationRecord
  include OrganizationRecord
  include ScheduledService

  belongs_to :branch, optional: true
  enum :holiday_type, { national: 0, regional: 1, local: 2, company: 3, special: 4 }, prefix: true,
                                                                                      validate: true
  enum :status, { inactive: 0, active: 1 }, validate: true
  validates :name, length: { maximum: 150 }, allow_nil: true
  validates :name, :holiday_date, presence: true
  validates :holiday_date, uniqueness: { scope: %i[company_id branch_id service_type], conditions: -> { kept } }
  validates :opens_at, :closes_at, absence: true, if: :is_closed?
  validates :opens_at, :closes_at, presence: true, unless: :is_closed?
  validates :closes_at, comparison: { greater_than: :opens_at }, if: -> { opens_at && closes_at }
  validate { errors.add(:branch, :invalid) if branch && branch.company_id != company_id }

  def open_at?(seconds)
    !is_closed? && (opens_at.seconds_since_midnight...closes_at.seconds_since_midnight).cover?(seconds)
  end
end
