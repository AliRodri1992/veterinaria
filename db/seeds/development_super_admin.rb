require_relative '../development_super_admin'

result = DevelopmentSuperAdmin.install
SeedProgress.log(result == :created ? 'Superadministrador local creado' : 'Superadministrador local ya configurado')
