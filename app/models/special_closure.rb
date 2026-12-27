# A UTC interruption, optionally open-ended. Cancellation keeps the record.
class SpecialClosure < ApplicationRecord
  include BranchRecord
  include ScheduledService

  enum :closure_type, { maintenance: 0, emergency: 1,
                        training: 2, inventory: 3,
                        vacation: 4, weather: 5, sanitary: 6, other: 7 },
       prefix: true, validate: true
  validates :title, length: { maximum: 150 }, allow_nil: true
  validates :title, :reason, :starts_at, presence: true
  validates :ends_at, comparison: { greater_than: :starts_at }, allow_nil: true
  validates :public_message, presence: true, if: :is_public?
  validates :affects_emergencies, inclusion: { in: [true] }, if: :emergency?
  validates :cancellation_reason, presence: true, if: :cancelled_at?

  scope :affecting, lambda { |service|
    service == :emergency ? where(affects_emergencies: true) : where(service_type: [nil, service])
  }

  scope :at, lambda { |time|
    where(cancelled_at: nil, starts_at: ..time).where('ends_at IS NULL OR ends_at > ?', time)
  }

  def state(at: Time.current)
    return :cancelled if cancelled_at?
    return :scheduled if at < starts_at
    return :finished if ends_at && at >= ends_at

    :ongoing
  end
end
