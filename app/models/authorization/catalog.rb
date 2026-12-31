module Authorization
  # Each file names one resource. The boolean indicates whether a key can be delegated.
  class Catalog
    def self.entries
      @entries ||= Rails.root.glob('config/permissions/*/*.yml').sort.each_with_object({}) do |path, result|
        load_file(path, result)
      end.freeze
    end

    def self.load_file(path, result)
      scope = path.dirname.basename.to_s
      YAML.safe_load_file(path).each do |action, delegable|
        key = "#{path.basename('.yml')}.#{action}"
        validate(key, scope, delegable)
        register(result, key, [scope, delegable].freeze)
      end
    end

    def self.register(result, key, definition)
      raise ArgumentError, key if result.key?(key)

      result[key] = definition
    end

    def self.validate(key, scope, delegable)
      raise ArgumentError, scope if [true, false].exclude?(delegable)
      return if Role.scope_types.key?(scope) && /\A[a-z][a-z0-9_]*[.][a-z][a-z0-9_]*\z/.match?(key)

      raise ArgumentError,
            key
    end

    def self.scope(key)
      entries.dig(key, 0)
    end

    def self.delegable?(key)
      entries.dig(key, 1) == true
    end

    def self.keys(scope)
      entries.filter_map { |key, definition| key if definition.first.eql?(scope) }
    end
  end
end
