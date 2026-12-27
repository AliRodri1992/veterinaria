# Contact details are independent of authentication.
module Reachable
  extend ActiveSupport::Concern

  included do
    has_many :addresses, as: :addressable, inverse_of: :addressable, dependent: :restrict_with_error
    has_many :phones, as: :phoneable, inverse_of: :phoneable, dependent: :restrict_with_error
    normalizes :email, with: ->(value) { value.strip.downcase.presence }
    validates :email, 'valid_email_2/email': true, allow_nil: true, length: { maximum: 254 }
  end
end
