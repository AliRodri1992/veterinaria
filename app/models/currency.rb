# Currency and its fractional precision.
class Currency < ApplicationRecord
  has_many :company_settings, dependent: :restrict_with_error
  has_many :branch_settings, dependent: :restrict_with_error

  has_many :countries, dependent: :restrict_with_error

  validates :code, :name, :symbol, :decimal_places, presence: true
  validates :code, uniqueness: true
  validates :code, format: { with: /\A[A-Z]{3}\z/ }
  validates :decimal_places, numericality: { only_integer: true, in: 0..6 }
end
