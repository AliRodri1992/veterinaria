# Personal profiles and institutional records share channels, not credentials.
module ContactChannels
  extend ActiveSupport::Concern

  included do
    has_many :addresses, as: :addressable, inverse_of: :addressable, dependent: :restrict_with_error
    has_many :phones, as: :phoneable, inverse_of: :phoneable, dependent: :restrict_with_error
  end
end
