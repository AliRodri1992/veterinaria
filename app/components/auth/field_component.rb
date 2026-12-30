module Auth
  # Use the same labels, icons and field metadata on all account screens.
  class FieldComponent < ViewComponent::Base
    # Immutable display and input metadata for one control.
    Field = Data.define(:label, :placeholder, :icon, :type)
    FIELDS = {
      first_name: Field.new('Nombre', 'Ana', :person, :text),
      last_name: Field.new('Apellido', 'López', :person, :text),
      password_confirmation: Field.new('Confirmar contraseña', 'Repite la contraseña', :lock, :password),
      current_password: Field.new('Contraseña actual', 'Tu contraseña', :lock, :password),
      email: Field.new('Correo electrónico', 'nombre@ejemplo.com', :mail, :email),
      password: Field.new('Contraseña', 'Tu contraseña', :lock, :password)
    }.freeze

    def initialize(scope, kind)
      super()
      @id = "#{scope}-#{kind}"
      @field = FIELDS.fetch(kind)
      @kind = kind
      password_type = scope == :login ? 'current-password' : 'new-password'
      @autocomplete = { first_name: 'given-name', last_name: 'family-name', email: 'email',
                        current_password: 'current-password' }.fetch(kind, password_type)
    end
  end
end
