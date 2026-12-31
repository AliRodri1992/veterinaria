# Local fixture only. Never adopt a pre-existing account or change a password.
module DevelopmentSuperAdmin
  EMAIL = 'superadmin@pawcare.test'.freeze
  KEY = 'DEVELOPMENT_SUPERADMIN_PASSWORD'.freeze

  def self.ensure_development!
    raise 'Solo se permite en desarrollo' unless Rails.env.development?
  end

  def self.install
    ensure_development!
    password = ENV.fetch(KEY).presence || raise('Falta la contraseña local')
    provision(password)
  end

  def self.provision(password)
    User.transaction do
      role = Authorization::Administrators.template.lock!
      existing = User.with_deleted.identified_by(EMAIL).lock.first
      next verify(existing, password) if existing

      raise 'Ya existe un administrador inicial' if PlatformMembershipRole.with_deleted.exists?(role_id: role.id)

      create_account(password)
    end
  end

  def self.verify(user, password)
    return :existing if user.kept? && user.super_admin? && user.valid_password?(password)

    raise 'La cuenta ya existe y no coincide con la semilla. No se modificó.'
  end

  def self.create_account(password)
    profile = UserProfile.new(first_name: 'Administrador', last_name: 'Sistema')
    User.create!(email: EMAIL, password:, password_confirmation: password, user_profile: profile,
                 status: :active, email_verified_at: Time.current)
    result = Platform::BootstrapSuperAdmin.call(email: EMAIL, password:)
    raise 'No se pudo inicializar el administrador' unless result == :created

    result
  end

  private_class_method :provision, :verify, :create_account
end
