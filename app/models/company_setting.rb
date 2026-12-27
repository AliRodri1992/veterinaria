# A single set of defaults lives for the lifetime of the tenant.
class CompanySetting < ApplicationRecord
  include OrganizationRecord
  include RegionalSettings

  belongs_to :time_zone
  validates :date_format, length: { maximum: 30 }, allow_nil: true
  validates :decimal_separator, :thousands_separator, length: { maximum: 1 }, allow_nil: true
  validates :company_id, uniqueness: true
  before_validation :set_defaults, on: :create, if: -> { company&.country }
  validate :valid_separators

  def self.unit(category, code)
    MeasurementCategory.find_by!(code: category).units_of_measure.find_by!(code: code)
  end

  private

  def set_defaults
    country = company.country
    self.language ||= country.language
    self.currency ||= country.currency
    set_units
  end

  def set_units
    self.time_zone ||= TimeZone.find_by!(identifier: 'UTC')
    self.weight_unit ||= CompanySetting.unit('mass', 'kg')
    self.temperature_unit ||= CompanySetting.unit('temperature', 'c')
    self.length_unit ||= CompanySetting.unit('length', 'cm')
  end

  def valid_separators
    errors.add(:decimal_separator, :invalid) unless SettingsResolver.new(self).distinct_separators?
    return unless persisted? && (decimal_separator_changed? || thousands_separator_changed?)

    BranchSetting.where(company_id: company_id).find_each do |override|
      errors.add(:base, :invalid) unless SettingsResolver.new(self, override).distinct_separators?
    end
  end
end
