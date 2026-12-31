module Auth
  # Use the same labels, icons and field metadata on all account screens.
  class FieldComponent < ViewComponent::Base
    # Immutable display and input metadata for one control.
    Field = Data.define(:placeholder, :icon, :type)
    # Values and validation results for this render only.
    Feedback = Data.define(:kind, :label, :value, :error)
    FIELDS = {
      first_name: Field.new('Ana', :person, :text),
      last_name: Field.new('López', :person, :text),
      password_confirmation: Field.new('Repite la contraseña', :lock, :password),
      current_password: Field.new('Tu contraseña', :lock, :password),
      email: Field.new('nombre@ejemplo.com', :mail, :email),
      password: Field.new('Tu contraseña', :lock, :password)
    }.freeze

    def initialize(scope, kind, label:, value:, error:)
      super()
      @id = "#{scope}-#{kind}"
      @field = FIELDS.fetch(kind)
      @feedback = Feedback.new(kind, label, value, error)
      password_type = scope == :login ? 'current-password' : 'new-password'
      @autocomplete = { first_name: 'given-name', last_name: 'family-name', email: 'email',
                        current_password: 'current-password' }.fetch(kind, password_type)
    end
  end
end
