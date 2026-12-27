# One sign-in surface shared by every account type.
module Auth
  # Keep credentials disabled and outside a form until sessions are implemented.
  class SignInComponent < ViewComponent::Base
    FIELDS = [
      { type: :email, label: 'Correo electrónico', placeholder: 'nombre@ejemplo.com', icon: :mail },
      { type: :password, label: 'Contraseña', placeholder: 'Tu contraseña', icon: :lock }
    ].freeze
  end
end
