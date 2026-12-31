require 'io/console'

namespace :platform do
  desc 'Initialize the first SaaS administrator using a verified personal account'
  task bootstrap_super_admin: :environment do
    abort 'Se requiere una terminal interactiva.' unless $stdin.tty?

    Authorization::Templates.install
    print 'Correo verificado de PawCare: '
    email = $stdin.gets.to_s.strip
    password = $stdin.getpass('Contraseña actual: ')
    result = Platform::BootstrapSuperAdmin.call(email:, password:)
    puts(result == :created ? 'Acceso creado. Vuelve a iniciar sesión.' : 'La plataforma ya fue inicializada.')
  rescue ActiveRecord::ActiveRecordError, Pundit::NotAuthorizedError
    abort 'Verifica la cuenta, la contraseña y el estado de la membresía. No se concedió acceso.'
  end

  desc 'Seed and verify the development-only administrator'
  task seed_development: :environment do
    require_relative '../../db/development_admin_setup'

    DevelopmentAdminSetup.run
  end
end
