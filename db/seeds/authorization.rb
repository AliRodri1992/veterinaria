Audited::Audit.as_user('system:authorization') do
  Authorization::Templates.install { |code| SeedProgress.log("Procesando rol #{code}") }
end
