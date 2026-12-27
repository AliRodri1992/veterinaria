SeedProgress.log('Cargando monedas')
[
  ['MXN', 'Peso mexicano', '$'], ['USD', 'Dólar estadounidense', '$'], ['CAD', 'Dólar canadiense', '$'],
  ['EUR', 'Euro', '€'], ['BRL', 'Real brasileño', 'R$']
].each do |code, name, symbol|
  Currency.create_with(name:, symbol:, decimal_places: 2).find_or_create_by!(code:)
end

SeedProgress.log('Cargando zonas horarias')
%w[UTC Europe/Madrid America/New_York America/Toronto America/Sao_Paulo].each do |identifier|
  TimeZone.find_or_create_by!(identifier:)
end
