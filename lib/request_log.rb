require 'time'

# Lograge also receives URLs, redirect targets and exception messages.
# Only publish explicitly selected fields, including for Action Cable events.
module RequestLog
  FIELDS = %i[method controller action status duration db view allocations].freeze

  def self.call(data, payload)
    data.slice(*FIELDS).merge(
      timestamp: Time.now.utc.iso8601(3),
      request_id: payload[:request]&.request_id,
      error_class: payload[:exception]&.first
    ).compact
  end
end
