# Groups units that share a base scale.
class MeasurementCategory < ApplicationRecord
  has_many :units_of_measure, class_name: 'UnitOfMeasure', inverse_of: :measurement_category,
                              dependent: :restrict_with_error

  validates :code, :name, presence: true
  validates :code, uniqueness: true
  validates :code, format: { with: /\A[a-z][a-z0-9_]*\z/ }
end
