# Converts a quantity to the base scale of its category.
class UnitOfMeasure < ApplicationRecord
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
