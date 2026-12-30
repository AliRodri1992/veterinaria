# Contact details are independent of authentication.
module Reachable
  extend ActiveSupport::Concern

  include ContactChannels

  included do
    normalizes :email, with: ->(value) { value.strip.downcase.presence }
    validates :email, 'valid_email_2/email': true, allow_nil: true, length: { maximum: 254 }
  end
end
