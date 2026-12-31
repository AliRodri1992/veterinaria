module Marketing
  # The public tour only renders sample data, never a signed-in workspace.
  class TourComponent < ViewComponent::Base
    TOPICS = {
      agenda: [:calendar, 'Agenda'],
      patients: [:paw, 'Pacientes'],
      families: [:file, 'Portal de tutores']
    }.freeze

    def initialize(visits:, pets:)
      super()
      @visits = visits
      @pets = pets
    end
  end
end
