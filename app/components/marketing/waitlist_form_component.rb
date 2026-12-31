module Marketing
  # Turbo replaces only the contents of the open dialog.
  class WaitlistFormComponent < ViewComponent::Base
    FIELDS = %i[full_name clinic email phone branches plan].freeze
    REQUIRED = %i[full_name clinic email].freeze

    def initialize(entry:, notice:, success: nil)
      super()
      @entry = entry
      @notice = notice
      @success = success
    end
  end
end
