# Reusable PawCare interface elements.
module Ui
  # Navigation and workspace chrome shared by the three dashboard layouts.
  class WorkspaceComponent < ViewComponent::Base
    def initialize(title:, group:, sections:, clinic: nil, name: nil)
      super()
      @title = title
      @group = group
      @sections = sections
      @clinic = clinic&.merge(profile: name.presence || group)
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
