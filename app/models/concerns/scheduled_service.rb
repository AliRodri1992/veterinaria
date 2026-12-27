# Service codes are shared across weekly schedules and exceptions.
module ScheduledService
  extend ActiveSupport::Concern
  include SoftDeletable

  included do
    enum :service_type, { regular: 0, emergency: 1, appointments: 2, pharmacy: 3, grooming: 4 },
         validate: { allow_nil: name == 'SpecialClosure' }
  end
end
