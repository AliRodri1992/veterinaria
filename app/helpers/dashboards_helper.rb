# Local-only data for the three workspace previews.
module DashboardsHelper
  PETS = {
    'Luna' => ['dog', 'Canina · 4 años', '09:00', 'Vacunación', 'Cartilla de vacunación'],
    'Milo' => ['cat', 'Felino · 2 años', '12:00', 'Consulta', 'Receta médica']
  }.freeze
  PET_NAMES = PETS.keys.freeze
  SECTIONS = {
    'portal' => { pets: [:paw, 'Mis mascotas'], appointments: [:calendar, 'Mis citas'],
                  records: [:file, 'Documentos compartidos'] },
    'app' => { agenda: [:calendar, 'Agenda'], patients: [:paw, 'Pacientes'], branches: [:building, 'Sucursales'] },
    'admin' => { clinics: [:building, 'Veterinarias'], subscriptions: [:file, 'Suscripciones'],
                 support: [:chat, 'Soporte'] }
  }.freeze
  CLINIC = {
    profile: 'Dra. Mariana García', avatar: 'MG', role: 'Administradora',
    active: 248, inpatients: 8, discharges: 3,
    columns: %w[Hora Paciente Servicio Estado],
    rows: [
      ['09:00', 'Luna', 'Vacunación', 'Confirmada', :success, 'Ana López · Canina · 4 años', 'dog'],
      ['10:30', 'Toby', 'Revisión', 'Pendiente', :warning, 'Carlos Ruiz · Canino · 6 años', 'dog'],
      ['12:00', 'Milo', 'Consulta', 'Confirmada', :success, 'Ana López · Felino · 2 años', 'cat'],
      ['13:15', 'Nala', 'Control dental', 'Confirmada', :success, 'Lucía Díaz · Felina · 5 años', 'cat'],
      ['16:00', 'Bruno', 'Desparasitación', 'Pendiente', :warning, 'Marcos Pérez · Canino · 1 año', 'dog']
    ],
    bars: [8, 12, 9, 14, 11, 6, 5],
    summary: ['Centro · 5 citas hoy', 'Norte · Sin citas hoy']
  }.freeze
  PLATFORM = {
    metrics: [[:grid, 'Veterinarias', 4], [:check, 'Planes activos', 3],
              [:calendar, 'En prueba', 1], [:chat, 'Casos abiertos', 2]],
    columns: %w[Sedes Veterinaria Plan Estado],
    rows: [
      ['2', 'Huellas', 'Profesional', 'Activa', :success, 'Centro y Norte · Facturación mensual'],
      ['1', 'Patitas', 'Básico', 'En prueba', :info, 'Centro · Prueba de 14 días'],
      ['4', 'Vet Sur', 'Empresarial', 'Activa', :success, 'Cuatro sucursales · Facturación anual'],
      ['1', 'Arca', 'Básico', 'Activa', :success, 'Sur · Facturación mensual']
    ],
    chart: 'Sesiones por día', bars: [52, 84, 61, 79, 96, 54, 38],
    summary: ['Huellas · Alta de sucursal', 'Patitas · Configuración inicial']
  }.freeze

  def self.tour_samples
    { visits: CLINIC[:rows].first(3), pets: PETS }
  end

  def selected_pet
    PET_NAMES.find { |name| name == params[:pet] }
  end

  def visible_pets
    selected_pet ? PETS.slice(selected_pet) : PETS
  end

  def dashboard_area
    request.path_parameters.fetch(:area)
  end

  def dashboard_sections
    SECTIONS.fetch(dashboard_area)
  end
end
