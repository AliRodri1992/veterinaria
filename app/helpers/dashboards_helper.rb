# Keep local demonstration content separate from the presentation components.
module DashboardsHelper
  PETS = {
    'Luna' => { pet: 'Canina · 4 años', visit: 'Vacunación · 09:00', document: 'Cartilla de vacunación' },
    'Milo' => { pet: 'Felino · 2 años', visit: 'Consulta · 12:00', document: 'Receta médica' }
  }.freeze

  PET_NAMES = PETS.keys.freeze
  SECTIONS = {
    'portal' => {
      pets: [:paw, 'Mis mascotas', :pet],
      appointments: [:calendar, 'Mis citas', :visit],
      records: [:file, 'Documentos compartidos', :document]
    },
    'app' => {
      patients: [:paw, 'Pacientes', ['Luna · Canina', 'Toby · Canino', 'Milo · Felino']],
      agenda: [:calendar, 'Agenda', ['09:00 · Vacunación', '10:30 · Revisión', '12:00 · Consulta']],
      branches: [:grid, 'Sucursales', ['Centro · 3 citas', 'Norte · Sin citas']]
    },
    'admin' => {
      clinics: [:grid, 'Veterinarias', ['Huellas · 2 sucursales', 'Patitas · 1 sucursal']],
      subscriptions: [:file, 'Suscripciones', ['Huellas · Profesional', 'Patitas · Básico']],
      support: [:chat, 'Soporte', ['1 solicitud abierta', '2 solicitudes resueltas']]
    }
  }.freeze

  def selected_pet
    PET_NAMES.find { |name| name == params[:pet] }
  end

  def dashboard_rows(source)
    return source if source.is_a?(Array)

    names = selected_pet ? [selected_pet] : PET_NAMES
    names.map { |name| "#{name} · #{PETS.fetch(name).fetch(source)}" }
  end

  def dashboard_sections
    SECTIONS.fetch(request.path_parameters.fetch(:area))
  end
end
