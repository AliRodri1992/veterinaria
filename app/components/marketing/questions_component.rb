module Marketing
  # Common questions for visitors comparing plans and features.
  class QuestionsComponent < ViewComponent::Base
    ANSWERS = {
      '¿Cómo ingresan el equipo y los tutores?' =>
        'Todos usarán el mismo inicio de sesión. Los permisos de cada cuenta determinarán qué podrá ver y hacer.',
      '¿Qué información verá cada tutor?' =>
        'Podrá consultar las citas de sus mascotas y documentos compartidos, como recetas y cartillas.',
      '¿Qué plan me conviene si trabajo por mi cuenta?' =>
        'El plan Básico está pensado para consultorios que necesitan organizar citas y consultar fichas de pacientes.',
      '¿Qué plan contempla varias sucursales?' =>
        'La propuesta Empresarial incluye la coordinación de equipos y la consulta de actividad por sucursal.',
      '¿Ya puedo contratar un plan?' =>
        'Todavía no. La contratación y los precios están pendientes de publicación. La vista previa no genera cargos.'
    }.freeze
  end
end
