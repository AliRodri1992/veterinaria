# IANA identifier used to resolve daylight saving rules.
class TimeZone < ApplicationRecord
  has_many :user_settings, dependent: :restrict_with_error
  has_many :branches, dependent: :restrict_with_error
  has_many :company_settings, dependent: :restrict_with_error

  has_many :cities, dependent: :restrict_with_error

  validates :identifier, presence: true
  validates :identifier, uniqueness: true
  validates :identifier, inclusion: { in: TZInfo::Timezone.all_identifiers }
end
