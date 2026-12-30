# Only presentation preferences can override organization defaults.
class UserSetting < ApplicationRecord
  include PersonalRecord

  REGIONAL = %i[language_id time_zone_id date_format time_format first_day_of_week].freeze
  belongs_to :language, optional: true
  belongs_to :time_zone, optional: true
  enum :theme, { system: 0, light: 1, dark: 2 }, prefix: true, validate: true
  enum :density, { comfortable: 0, compact: 1, spacious: 2 }, prefix: true, validate: true
  enum :font_size, { small: 0, medium: 1, large: 2, extra_large: 3 }, prefix: true, validate: true
  validates :first_day_of_week, inclusion: { in: 1..7 }, allow_nil: true
  validates :time_format, inclusion: { in: [0, 1] }, allow_nil: true
  validates :date_format, inclusion: { in: %w[dd/mm/yyyy mm/dd/yyyy yyyy-mm-dd] }, length: { maximum: 30 },
                          allow_nil: true
  validates :records_per_page, inclusion: { in: [10, 25, 50, 100] }

  def regional(key, branch: nil, fallback: nil)
    raise ArgumentError unless REGIONAL.include?(key)

    self[key] || self.class.branch_value(key, branch) || fallback
  end

  def self.branch_value(key, branch)
    key == :time_zone_id ? branch&.time_zone_id : branch&.settings&.fetch(key)
  end
end
