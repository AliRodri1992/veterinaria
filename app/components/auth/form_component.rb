module Auth
  # Shared title, introduction and form behavior for public account screens.
  class FormComponent < ViewComponent::Base
    def initialize(url:, title:, description: nil, variant: nil)
      super()
      @url = url
      @title = title
      @description = description
      @variant = variant
    end
  end
end
