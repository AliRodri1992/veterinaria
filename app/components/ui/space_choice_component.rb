module Ui
  # An explicit choice is posted with the session's observed context version.
  class SpaceChoiceComponent < ViewComponent::Base
    def initialize(label:, version:, **selection)
      super()
      @label = label
      @version = version
      @selection = selection
    end
  end
end
