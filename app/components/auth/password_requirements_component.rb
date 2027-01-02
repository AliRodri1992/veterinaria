module Auth
  # Keep the password policy beside the field until typing starts.
  class PasswordRequirementsComponent < ViewComponent::Base
    def initialize(minimum:, maximum:)
      super()
      @minimum = minimum
      @maximum = maximum
    end
  end
end
