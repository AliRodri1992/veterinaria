module Branches
  # Evaluate one service in branch-local time. Closure boundaries remain absolute.
  class Availability
    def initialize(branch)
      @branch = branch
    end

    def open?(at: Time.current, service: :regular)
      return false unless operating?
      return false if service == :emergency && !@branch.provides_emergency_service?
      return false if interrupted?(at, service)

      local = at.in_time_zone(@branch.time_zone.identifier)
      scheduled?(local.to_date, local.seconds_since_midnight, service)
    end

    private

    def operating?
      company = @branch.company
      @branch.active? && !@branch.deleted? && company.active? && !company.deleted?
    end

    def interrupted?(at, service)
      @branch.special_closures.at(at).affecting(service).exists?
    end

    def scheduled?(date, seconds, service)
      holiday = holiday_for(date, service)
      return holiday.open_at?(seconds) if holiday
      return true if service == :emergency && @branch.emergency_24_hours?

      @branch.business_hours.active.where(service_type: service).any? { |hours| hours.covers?(date, seconds) }
    end

    def holiday_for(date, service)
      @branch.company.holidays.active.where(holiday_date: date, service_type: service, branch_id: [nil, @branch.id])
             .order('branch_id ASC NULLS LAST').first
    end
  end
end
