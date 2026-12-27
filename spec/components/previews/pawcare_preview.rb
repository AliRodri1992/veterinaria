# @label PawCare Vet
class PawcarePreview < ViewComponent::Preview
  layout 'application'

  # @label Botones y estados
  def buttons
    render_with_template
  end

  # @label Iconos y etiquetas
  def icons
    render_with_template
  end

  # @label Navegación y tarjetas
  def layouts
    render_with_template
  end
end
