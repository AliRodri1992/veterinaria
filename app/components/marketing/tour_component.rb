module Marketing
  # The public tour only renders sample data, never a signed-in workspace.
  class TourComponent < ViewComponent::Base
    TOPICS = {
      agenda: [:calendar, 'Agenda', 'Revisa las citas y detecta las que faltan por confirmar.'],
      patients: [:paw, 'Pacientes', 'Encuentra el motivo de la visita y los datos del tutor.'],
      families: [:file, 'Portal de tutores', 'Comparte citas y documentos con cada familia.']
    }.freeze

    def initialize(visits:, pets:)
      super()
      @visits = visits
      @pets = pets
    end
  end
end
