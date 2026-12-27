# Branch values may be nil to inherit the corresponding company preference.
module RegionalSettings
  extend ActiveSupport::Concern

  UNITS = { weight_unit: 'mass', length_unit: 'length', temperature_unit: 'temperature' }.freeze

  included do
    optional = name == 'BranchSetting'
    belongs_to :language, optional: optional
    belongs_to :currency, optional: optional
    UNITS.each_key { |key| belongs_to key, class_name: 'UnitOfMeasure', optional: optional }

    validates :first_day_of_week, inclusion: { in: 1..7 }, allow_nil: optional
    validates :time_format, inclusion: { in: [0, 1] }, allow_nil: optional
    validates :date_format, inclusion: { in: %w[dd/mm/yyyy mm/dd/yyyy yyyy-mm-dd] }, allow_nil: optional
    validates :decimal_separator, inclusion: { in: ['.', ','] }, allow_nil: optional
    validates :thousands_separator, inclusion: { in: ['.', ',', ' '] }, allow_nil: optional
    validates :appointment_duration, :appointment_interval, numericality: { only_integer: true,
                                                                            greater_than: 0 }, allow_nil: optional
    validates :booking_advance_days, :minimum_booking_notice, :cancellation_notice_hours,
              numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: optional
    validate :unit_categories
    before_destroy { throw :abort }
  end

  private

  def unit_categories
    UNITS.each do |key, category|
      unit = public_send(key)
      errors.add(key, :invalid) if unit && unit.measurement_category.code != category
    end
  end
end
