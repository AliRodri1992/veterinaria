# Reusable PawCare interface elements.
module Ui
  # Native controls share a single state model across all visual variants.
  class ButtonComponent < ViewComponent::Base
    FAMILIES = %i[primary secondary tertiary success danger warning info ai neutral].freeze
    VARIANTS = %i[solid outline soft ghost].freeze
    SIZES = %i[xs sm md lg xl].freeze

    def initialize(label, icon: nil, loading: nil, **options)
      super()
      @label = label
      @icon = icon
      @loading = loading
      @options = options
      styles = options.extract!(:family, :variant, :size)
      @options[:class] = [options[:class], self.class.styles(**styles)]
    end

    def self.styles(family: :primary, variant: :solid, size: :md)
      ['btn', 'pc-button', choice(FAMILIES, family), choice(VARIANTS, variant), choice(SIZES, size)]
    end

    def self.choice(allowed, value)
      raise ArgumentError, 'Invalid button style' unless allowed.include?(value.to_sym)

      "pc-#{value}"
    end
    private_class_method :choice

    private

    def attributes
      @options.merge(type: @options.fetch(:type, 'button'), disabled: @loading || @options[:disabled],
                     class: class_names(@options[:class]),
                     aria: @options.fetch(:aria, {}).merge(busy: @loading))
    end
  end
end
