# Nil means inheritance. False and zero are intentional overrides.
class SettingsResolver
  def initialize(defaults, overrides = nil)
    @defaults = defaults
    @overrides = overrides
  end

  def fetch(key)
    value = @overrides&.[](key)
    value.equal?(nil) ? @defaults[key] : value
  end

  def distinct_separators?
    fetch(:decimal_separator) != fetch(:thousands_separator)
  end
end
