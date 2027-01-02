module Auth
  # Use the same labels, icons and field metadata on all account screens.
  class FieldComponent < ViewComponent::Base
    # Immutable display and input metadata for one control.
    Field = Data.define(:placeholder, :icon, :type)
    # Values and validation results for this render only.
    Feedback = Data.define(:kind, :label, :value, :error, :maxlength)
    FIELDS = {
      first_name: Field.new(:first_name, :person, :text),
      last_name: Field.new(:last_name, :person, :text),
      password_confirmation: Field.new(:confirmation, :lock, :password),
      current_password: Field.new(:password, :lock, :password),
      email: Field.new(:email, :mail, :email),
      password: Field.new(:password, :lock, :password)
    }.freeze

    def initialize(scope, feedback)
      super()
      kind = feedback.kind
      @id = "#{scope}-#{kind}"
      @field = FIELDS.fetch(kind)
      @feedback = feedback
      password_type = scope == :login ? 'current-password' : 'new-password'
      @autocomplete = { first_name: 'given-name', last_name: 'family-name', email: 'email',
                        current_password: 'current-password' }.fetch(kind, password_type)
    end

    private

    def visibility_labels
      if @feedback.kind == :password_confirmation
        [t('identity.password.show_confirmation'), t('identity.password.hide_confirmation')]
      else
        [t('identity.password.show'), t('identity.password.hide')]
      end
    end
  end
end
