module Auth
  # Use the same labels, icons and local-only fields on all account screens.
  class FieldComponent < ViewComponent::Base
    # Immutable display and input metadata for one control.
    Field = Data.define(:label, :placeholder, :icon, :type)
    FIELDS = {
      clinic: Field.new('Nombre de la veterinaria', 'Clínica Patitas', :building, :text),
      contact: Field.new('Nombre de la persona responsable', 'Ana López', :person, :text),
      email: Field.new('Correo electrónico', 'nombre@ejemplo.com', :mail, :email),
      password: Field.new('Contraseña', 'Tu contraseña', :lock, :password)
    }.freeze

    def initialize(scope, kind)
      super()
      @id = "#{scope}-#{kind}"
      @field = FIELDS.fetch(kind)
    end
  end
end
