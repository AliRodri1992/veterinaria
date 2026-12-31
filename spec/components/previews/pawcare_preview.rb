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

  # @label Funcionalidades
  def tour
    render Marketing::TourComponent.new(**DashboardsHelper.tour_samples)
  end

  # @label Beneficios
  def benefits
    render Marketing::BenefitsComponent.new
  end

  # @label Acceso anticipado
  def early_access
    render_with_template
  end

  # @label Planes
  def plans
    render Marketing::PlansComponent.new
  end

  # @label Pie de página
  def footer
    render Marketing::FooterComponent.new
  end

  # @label Preguntas frecuentes
  def questions
    render Marketing::QuestionsComponent.new
  end

  # @label Validaciones de formularios
  def form_validation
    draft = Role.new
    draft.errors.add(:name, :blank)
    render_with_template(locals: { draft: })
  end

  # @label Inicio de sesión
  def sign_in
    render Auth::SignInComponent.new
  end

  # @label Registrar mi veterinaria
  def registration
    render Auth::RegistrationComponent.new
  end

  # @label Recuperar contraseña
  def recovery
    render Auth::RecoveryComponent.new
  end

  # @label Actividad semanal
  def activity
    render Ui::ActivityComponent.new('Citas por día', values: [8, 12, 9, 14, 11, 6, 5])
  end

  # @label Navegación y tarjetas
  def layouts
    render_with_template
  end
end
