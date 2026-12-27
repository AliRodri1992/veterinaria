# Reusable PawCare interface elements.
module Ui
  # Panels share heading hierarchy, spacing and optional iconography.
  class CardComponent < ViewComponent::Base
    def initialize(title, icon: nil)
      super()
      @title = title
      @icon = icon
    end
  end
end
