# Reusable weekly graph with a text value for each day.
module Ui
  # Render bars relative to the busiest day of this week.
  class ActivityComponent < ViewComponent::Base
    DAYS = %w[Lun Mar Mié Jue Vie Sáb Dom].freeze

    def initialize(title, values:)
      super()
      @title = title
      @values = values
      @peak = [values.max, 1].max
    end
  end
end
