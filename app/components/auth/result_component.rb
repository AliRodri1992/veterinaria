module Auth
  # Feedback for flows that no longer require credentials.
  class ResultComponent < ViewComponent::Base
    def initialize(title:, message:)
      super()
      @title = title
      @message = message
    end
  end
end
