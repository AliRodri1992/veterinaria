module Marketing
  # Common questions for visitors comparing plans and features.
  class QuestionsComponent < ViewComponent::Base
    ANSWERS = {
      '¿Cómo accede cada persona a su cuenta?' =>
        'El equipo y los tutores usarán el mismo inicio de sesión. Los permisos de la cuenta determinarán el acceso.',
      '¿Qué información verá cada tutor?' =>
        'Podrá consultar las citas de sus mascotas y documentos compartidos, como recetas y cartillas.',
      '¿Qué plan contempla varias sucursales?' =>
        'La propuesta Empresarial incluye la coordinación de equipos y la consulta de actividad por sucursal.',
      '¿Ya puedo contratar un plan?' =>
        'Todavía no. La contratación y los precios están pendientes de publicación. La vista previa no genera cargos.'
    }.freeze
  end
end
