module Auth
  # Render only after the recovery link has been checked.
  class ResetPasswordComponent < ViewComponent::Base
    def initialize(token:)
      super()
      @token = token
    end
  end
end
