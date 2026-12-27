# Reusable PawCare interface elements.
module Ui
  # The clinical demo uses local messages and preferences without contacting a service.
  class WorkspaceToolsComponent < ViewComponent::Base
    LANGUAGES = { 'ES' => 'Español', 'EN' => 'English', 'PT' => 'Português' }.freeze
    PANELS = { bell: 'Notificaciones', chat: 'Chat', sparkles: 'Asistente IA' }.freeze

    def initialize(clinic:)
      super()
      @clinic = clinic
    end
  end
end
