# Sparse overrides for one facility.
class BranchSetting < ApplicationRecord
  include BranchRecord
  include RegionalSettings

  validates :date_format, length: { maximum: 30 }, allow_nil: true
  validates :decimal_separator, :thousands_separator, length: { maximum: 1 }, allow_nil: true
  validates :branch_id, uniqueness: true
  validate :valid_effective_settings, if: :company

  private

  def valid_effective_settings
    defaults = company.company_setting
    errors.add(:decimal_separator, :invalid) unless SettingsResolver.new(defaults, self).distinct_separators?
  end
end
