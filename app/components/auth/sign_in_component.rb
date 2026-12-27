# One sign-in surface shared by every account type.
module Auth
  # Preview controls are never submitted. Only local environments allow typing.
  class SignInComponent < ViewComponent::Base
    def initialize
      super
      @preview = Rails.env.local?
    end
  end
end
