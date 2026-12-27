# Reusable PawCare interface elements.
module Ui
  # Each indicator accepts an optional line of supporting detail.
  class MetricsComponent < ViewComponent::Base
    def initialize(items)
      super()
      @items = items
    end
  end
end
