require_relative 'development_super_admin'
require_relative 'seed_progress'

# Explicit local setup. Read the mounted file even when Compose has an older environment.
module DevelopmentAdminSetup
  def self.run(path = Rails.root.join('.env.development'))
    DevelopmentSuperAdmin.ensure_development!

    ENV[DevelopmentSuperAdmin::KEY] = local_password(path)
    SeedProgress.run(%w[authorization development_super_admin])
    check_login
  end

  def self.local_password(path)
    key = DevelopmentSuperAdmin::KEY
    File.open(path, File::RDWR | File::CREAT | File::APPEND | File::NOFOLLOW, 0o600) do |file|
      file.flock(File::LOCK_EX)
      file.chmod(0o600)
      value = Dotenv.parse(path.to_s)[key]
      return value if value.present?
      raise "Revisa #{key} en .env.development" if value

      generate_password(file)
    end
  end

  def self.generate_password(file)
    if User.with_deleted.identified_by(DevelopmentSuperAdmin::EMAIL).exists?
      raise 'El correo ya está registrado. Revisa la configuración local.'
    end
    if PlatformMembershipRole.with_deleted.joins(:role).exists?(roles: { code: 'super_admin' })
      raise 'Ya existe un administrador inicial'
    end

    password = SecureRandom.urlsafe_base64(32)
    file.puts("\n#{DevelopmentSuperAdmin::KEY}=#{password}")
    password
  end

  def self.check_login
    client = ActionDispatch::Integration::Session.new(Rails.application)
    client.host! 'localhost'
    client.get '/login'
    raise 'El formulario no está disponible' unless client.response.ok?

    token = Nokogiri::HTML(client.response.body).at_css('form[action="/login"] input[name="authenticity_token"]')
    client.post '/login', params: { email: DevelopmentSuperAdmin::EMAIL, password: ENV.fetch(DevelopmentSuperAdmin::KEY),
                                    authenticity_token: token&.[]('value') }
    verify_dashboard(client)
  end

  def self.verify_dashboard(client)
    unless client.response.redirect? && URI(client.response.location).path == '/admin/dashboard'
      raise 'Falló el inicio de sesión'
    end

    client.follow_redirect!
    raise 'El panel no respondió correctamente' unless client.response.ok?

    logout(client)
    SeedProgress.log('Acceso verificado en /admin/dashboard y sesión de prueba cerrada')
  end

  def self.logout(client)
    csrf = Nokogiri::HTML(client.response.body).at_css('meta[name="csrf-token"]')
    client.delete '/logout', headers: { 'X-CSRF-Token' => csrf&.[]('content') }
    raise 'No se pudo cerrar la sesión de prueba' unless client.response.redirect?
  end

  private_class_method :local_password, :generate_password, :check_login, :verify_dashboard, :logout
end
