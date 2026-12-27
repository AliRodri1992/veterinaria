# Postal identifier stored as text to preserve leading zeros.
class PostalCode < ApplicationRecord
  has_many :addresses, dependent: :restrict_with_error

  belongs_to :country
  has_many :settlements, dependent: :restrict_with_error

  validates :country_id, comparison: { equal_to: :country_id_in_database }, on: :update
  validates :code, presence: true
  validates :code, uniqueness: { scope: :country_id }
  normalizes :code, with: ->(value) { value.strip.upcase }
  validate :matches_country, if: :country

  private

  def matches_country
    errors.add(:code, :invalid) unless AddressFormat.new(country.code).valid_postal_code?(code)
  rescue KeyError
    errors.add(:country, :invalid)
  end
end
