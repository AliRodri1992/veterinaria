# Reusable PawCare interface elements.
module Ui
  # Navigation and workspace chrome shared by the three dashboard layouts.
  class WorkspaceComponent < ViewComponent::Base
    def initialize(title:, group:, sections:)
      super()
      @title = title
      @group = group
      @sections = sections
    end
  end
end
