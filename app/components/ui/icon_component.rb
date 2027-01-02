# Reusable PawCare interface elements.
module Ui
  # Decorative symbols inherit the surrounding control's text color.
  class IconComponent < ViewComponent::Base
    NAMES = %i[grid building person mail lock eye eye_off paw chevron menu search bell chat sparkles sun moon plus check
               file settings copy external calendar alert trash globe].freeze

    def initialize(name)
      super()
      @name = name.to_sym
      raise ArgumentError, 'Unknown icon' unless NAMES.include?(@name)
    end

    def call
      tag.svg(class: 'pc-icon', aria: { hidden: true }, focusable: false) do
        tag.use(href: "#{helpers.asset_path('pawcare/icons.svg')}##{@name}")
      end
    end
  end
end
