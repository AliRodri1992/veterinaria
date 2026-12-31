module Marketing
  # The public overview describes workflows without promising measurable outcomes.
  class BenefitsComponent < ViewComponent::Base
    BENEFITS = [
      [:building, 'Agenda por sucursal', 'Distingue las citas confirmadas de las que aún requieren respuesta.'],
      [:paw, 'Ficha del paciente', 'Consulta el motivo de la visita y los datos del tutor antes de la cita.'],
      [:file, 'Seguimiento en casa', 'Comparte recetas y cartillas con cada familia desde el portal de tutores.']
    ].freeze
  end
end
