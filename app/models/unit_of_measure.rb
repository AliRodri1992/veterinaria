# Converts a quantity to the base scale of its category.
class UnitOfMeasure < ApplicationRecord
  has_many :weight_company_settings, class_name: 'CompanySetting', foreign_key: :weight_unit_id,
                                     inverse_of: :weight_unit, dependent: :restrict_with_error
  has_many :temperature_company_settings, class_name: 'CompanySetting', foreign_key: :temperature_unit_id,
                                          inverse_of: :temperature_unit, dependent: :restrict_with_error
  has_many :length_company_settings, class_name: 'CompanySetting', foreign_key: :length_unit_id,
                                     inverse_of: :length_unit, dependent: :restrict_with_error
  has_many :weight_branch_settings, class_name: 'BranchSetting', foreign_key: :weight_unit_id,
                                    inverse_of: :weight_unit, dependent: :restrict_with_error
  has_many :temperature_branch_settings, class_name: 'BranchSetting', foreign_key: :temperature_unit_id,
                                         inverse_of: :temperature_unit, dependent: :restrict_with_error
  has_many :length_branch_settings, class_name: 'BranchSetting', foreign_key: :length_unit_id,
                                    inverse_of: :length_unit, dependent: :restrict_with_error

  self.table_name = 'units_of_measure'

  belongs_to :measurement_category

  validates :code, :name, :symbol, :factor, :offset, presence: true
  validates :code, uniqueness: { scope: :measurement_category_id }
  validates :factor, numericality: { greater_than: 0 }
  validates :offset, numericality: true

  def to_base(amount)
    (BigDecimal(amount.to_s) * factor) + offset
  end
end
