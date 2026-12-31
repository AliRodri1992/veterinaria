module Marketing
  # Proposed scopes only. No checkout or billing contract is implied.
  class PlansComponent < ViewComponent::Base
    # Each plan also contains the capabilities of the preceding plans.
    Plan = Data.define(:name, :audience, :icon, :description, :feature, :example)
    PLANS = [
      Plan.new('Básico', 'Consultorio', :paw, 'Para quien atiende en un consultorio independiente.',
               'Ficha de pacientes', 'Consulta la ficha de Luna antes de su cita de vacunación.'),
      Plan.new('Profesional', 'Clínica', :person, 'Para clínicas que coordinan varios equipos de trabajo.',
               'Coordinación de equipos', 'Revisa con recepción las citas pendientes antes de comenzar las consultas.'),
      Plan.new('Empresarial', 'Varias sucursales', :building, 'Para quienes supervisan una red de clínicas.',
               'Actividad por sucursal', 'Consulta la actividad de las sedes Centro y Norte por separado.')
    ].freeze

    DEFAULT_INDEX = 1
    NAMES = PLANS.map(&:name).freeze

    def self.features(index)
      ['Agenda de consultas'] + PLANS.take(index + 1).map(&:feature)
    end
  end
end
