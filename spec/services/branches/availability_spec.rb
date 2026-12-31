require 'rails_helper'
require_relative '../../support/clinic'

RSpec.describe Branches::Availability do
  subject(:availability) { described_class.new(branch) }

  include_context 'with a clinic'
  before do
    assign_owner
    branch
    company.active!
  end

  let(:monday) { Date.new(2026, 12, 28) }
  let(:instant) { Time.utc(2026, 12, 28, 9) }

  def hours(**options)
    branch.business_hours.build(company:, day_of_week: 1, opens_at: '09:00', closes_at: '12:00',
                                effective_from: monday, **options)
  end

  def closure(**options)
    branch.special_closures.create!(company:, title: 'Maintenance', reason: 'Repairs', starts_at: instant, **options)
  end

  it 'uses local time and allows consecutive shifts but rejects overlapping ones', :aggregate_failures do
    hours.save!
    expect(hours(opens_at: '10:00')).not_to be_valid
    expect(hours(opens_at: '12:00', closes_at: '13:00')).to be_valid
    expect(hours(closes_at: '07:00')).not_to be_valid
    expect(availability.open?(at: instant)).to be(true)
    expect(availability.open?(at: instant + 2.hours)).to be(false)
    company.suspended!
    expect(availability.open?(at: instant)).to be(false)
  end

  it 'checks midnight and respects the last shift start date', :aggregate_failures do
    hours(opens_at: '22:00', closes_at: '02:00', ends_next_day: true, effective_until: monday).save!
    expect(hours(day_of_week: 2, opens_at: '01:00')).not_to be_valid
    expect(hours(day_of_week: 2, opens_at: '01:00', effective_from: monday + 7)).to be_valid
    expect(availability.open?(at: instant + 15.hours)).to be(true)
    expect(availability.open?(at: instant + 16.hours)).to be(false)
  end

  it 'prioritizes closures over branch exceptions and company holidays', :aggregate_failures do
    hours.save!
    company.holidays.create!(holiday_date: monday, name: 'Holiday')
    expect(availability.open?(at: instant)).to be(false)
    branch.holidays.create!(company:, holiday_date: monday, name: 'Reduced', is_closed: false,
                            opens_at: '10:00', closes_at: '11:00')
    expect(availability.open?(at: instant)).to be(true)
    closure
    expect(availability.open?(at: instant)).to be(false)
  end

  it 'tracks cancellation without erasing the interruption', :aggregate_failures do
    event = closure(ends_at: instant + 1.hour)
    expect(event.state(at: instant - 1.second)).to eq(:scheduled)
    expect(event.state(at: instant)).to eq(:ongoing)
    expect(event.state(at: instant + 1.hour)).to eq(:finished)
    expect(event.update(cancelled_at: instant)).to be(false)
    event.update!(cancellation_reason: 'Resolved')
    expect(event.state).to eq(:cancelled)
  end

  it 'only interrupts emergency care when explicitly requested', :aggregate_failures do
    expect(availability.open?(at: instant, service: :emergency)).to be(false)
    branch.update!(provides_emergency_service: true, emergency_24_hours: true)
    event = closure
    expect(availability.open?(at: instant, service: :emergency)).to be(true)
    event.update!(affects_emergencies: true)
    expect(availability.open?(at: instant, service: :emergency)).to be(false)
  end
end
