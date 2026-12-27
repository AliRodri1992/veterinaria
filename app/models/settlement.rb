# Links a locality and a postal code in the same country.
class Settlement < ApplicationRecord
  has_many :addresses, dependent: :restrict_with_error

  belongs_to :postal_code
  belongs_to :city
  belongs_to :settlement_type

  validates :name, presence: true
  validates :name, uniqueness: { scope: %i[postal_code_id city_id settlement_type_id] }
  validate :same_country

  private

  def same_country
    return unless city && postal_code

    errors.add(:postal_code, :invalid) unless city.administrative_division&.country_id == postal_code.country_id
  end
end
