# Reusable PawCare interface elements.
module Ui
  # A text label carries the meaning even when color is unavailable.
  class StatusComponent < ViewComponent::Base
    TONES = %i[success warning danger info ai neutral error pending brand].freeze

    def initialize(label, tone: :neutral)
      super()
      raise ArgumentError, 'Unknown status' unless TONES.include?(tone.to_sym)

      @tone = tone
      @label = label
    end

    def call
      tag.span(@label, class: "pc-status pc-status-#{@tone}")
    end
  end
end
