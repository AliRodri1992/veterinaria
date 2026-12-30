# Catalog entries take precedence over free text when formatting.
class Address < ApplicationRecord
  include OwnedRecord

  owned_by :addressable, types: %w[Company Branch Contact UserProfile]
  belongs_to :country
  belongs_to :administrative_division, optional: true
  belongs_to :municipality, class_name: 'AdministrativeDivision', optional: true
  belongs_to :city, optional: true
  belongs_to :postal_code, optional: true
  belongs_to :settlement, optional: true

  enum :address_type, { business: 0, fiscal: 1, operational: 2, billing: 3, shipping: 4, other: 5 },
       prefix: true, validate: true
  validates :label, length: { maximum: 100 }, allow_nil: true
  validates :street, 'address_line_2', length: { maximum: 200 }, allow_nil: true
  validates :external_number, :internal_number, length: { maximum: 30 }, allow_nil: true
  validates :postal_code_text, length: { maximum: 20 }, allow_nil: true
  validates :city_text, :division_text, :municipality_text, :settlement_text, length: { maximum: 150 }, allow_nil: true
  validates :street, presence: true
  validates :address_type, uniqueness: { scope: %i[company_id addressable_type addressable_id],
                                         conditions: -> { kept.where(is_primary: true) } }, if: :is_primary?
  validates :latitude, numericality: { in: -90..90 }, allow_nil: true
  validates :longitude, numericality: { in: -180..180 }, allow_nil: true
  validate :geography
  validate :postal_rules, if: :country

  before_destroy :preserve_public_address

  def formatted_lines
    AddressFormat.new(country.code).lines_for(postal_fields)
  end

  private

  def preserve_public_address
    return unless addressable_type == 'Branch'

    branch = Branch.lock.find(addressable_id)
    return if !branch.is_public? || branch.addresses.where.not(id:).exists?

    errors.add(:base, :invalid)
    throw :abort
  end

  def postal_fields
    street_line = [street, external_number, internal_number, self['address_line_2']].compact_blank.join(' ')
    locality_fields.merge(street: street_line,
                          postal_code: postal_code&.code || postal_code_text)
  end

  def locality_fields
    { administrative_division: division_name,
      city: city&.name || city_text, settlement: settlement&.name || settlement_text,
      municipality: municipality&.name || municipality_text }
  end

  def division_name
    administrative_division&.name || division_text
  end

  def postal_rules
    formatted_lines
  rescue ArgumentError, KeyError
    errors.add(:base, :invalid)
  end

  def geography
    errors.add(:latitude, :invalid) if latitude.present? != longitude.present?
    errors.add(:country, :invalid) unless same_country?
    errors.add(:settlement, :invalid) if settlement && !matching_settlement?
    validate_hierarchy
    validate_sources
  end

  def same_country?
    [administrative_division, municipality, postal_code].compact.all? { |area| area.country_id == country_id }
  end

  def validate_hierarchy
    errors.add(:municipality, :invalid) if municipality && municipality.parent != administrative_division
    errors.add(:city, :invalid) if city && city.administrative_division != (municipality || administrative_division)
  end

  def matching_settlement?
    settlement.city == city && settlement.postal_code == postal_code
  end

  def validate_sources
    %i[city settlement postal_code municipality administrative_division].each do |field|
      text = field == :administrative_division ? :division : field
      errors.add(field, :invalid) if self["#{field}_id"] && self["#{text}_text"]
    end
  end
end
