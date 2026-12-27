# Reusable PawCare interface elements.
module Ui
  # Navigation and workspace chrome shared by the three dashboard layouts.
  class WorkspaceComponent < ViewComponent::Base
    def initialize(title:, group:, sections:, clinic: nil)
      super()
      @title = title
      @group = group
      @sections = sections
      @clinic = clinic
    end

    private

    def initials
      @group.split.first(2).map(&:first).join.upcase
    end

    def avatar
      @clinic ? @clinic.fetch(:avatar) : initials
    end

    def profile
      @clinic ? @clinic.fetch(:profile) : @group
    end
  end
end
