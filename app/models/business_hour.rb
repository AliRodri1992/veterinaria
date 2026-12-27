# A weekly half-open interval in the branch's wall clock.
class BusinessHour < ApplicationRecord
  include BranchRecord
  include ScheduledService

  enum :status, { inactive: 0, active: 1 }, validate: true
  validates :day_of_week, inclusion: { in: 1..7 }
  validates :opens_at, :closes_at, :effective_from, presence: true
  validates :effective_until, comparison: { greater_than_or_equal_to: :effective_from }, allow_nil: true
  validates :opens_at, uniqueness: { scope: %i[branch_id day_of_week service_type effective_from],
                                     conditions: -> { kept.active } }, if: :active?
  validate :check_interval, if: -> { errors.empty? }

  def covers?(date, seconds)
    offset = (date.cwday - day_of_week) % 7
    (effective_from..effective_until).cover?(date - offset) && interval.cover?(seconds + (offset * 86_400))
  end

  def interval
    finish = closes_at.seconds_since_midnight
    (opens_at.seconds_since_midnight...(ends_next_day? ? finish + 86_400 : finish))
  end

  private

  def check_interval
    errors.add(:closes_at, :invalid) if ends_next_day? != (closes_at <= opens_at)
    return unless active? && errors.empty?

    validate_conflicts
  end

  def validate_conflicts
    Branch.lock.find(branch_id)
    others = self.class.active.where(branch_id:, service_type:).where.not(id:)
    errors.add(:opens_at, :taken) if others.any? { |other| overlaps?(other) }
  end

  def overlaps?(other)
    shift = ((other.day_of_week - day_of_week + 3) % 7) - 3
    return false unless common_date?(other, shift)

    span = other.interval
    seconds = shift * 86_400
    interval.overlap?((span.begin + seconds)...(span.end + seconds))
  end

  def common_date?(other, shift)
    start = [effective_from, other.effective_from - shift].max
    first = start + ((day_of_week - start.cwday) % 7)
    last = [effective_until, other.effective_until&.-(shift)].compact.min
    !last || first <= last
  end
end
