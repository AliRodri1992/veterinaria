# Interprets country-specific postal syntax and domestic address line order.
class AddressFormat
  RULES = YAML.safe_load_file(Rails.root.join('config/address_formats.yml')).freeze

  def initialize(country_code)
    @rules = RULES.fetch(country_code.to_s.strip.upcase)
  end

  def required_fields
    @rules.fetch('required').map(&:to_sym)
  end

  def valid_postal_code?(value)
    /\A(?:#{@rules.fetch('postal_pattern')})\z/.match?(value.to_s.strip.upcase)
  end

  def lines_for(attributes)
    fields = attributes.symbolize_keys.transform_values { |value| value.to_s.strip.presence }.compact
    validate_fields(fields)
    formatted_lines(fields.merge(postal_code: fields.fetch(:postal_code).upcase))
  end

  private

  def validate_fields(fields)
    missing = required_fields - fields.keys
    raise ArgumentError, "Missing fields: #{missing.join(', ')}" if missing.any?
    raise ArgumentError, 'Invalid postal code' unless valid_postal_code?(fields[:postal_code])
  end

  def formatted_lines(fields)
    @rules.fetch('lines').filter_map do |line|
      fields.values_at(*line.map(&:to_sym)).compact.join(' ').presence
    end
  end
end
