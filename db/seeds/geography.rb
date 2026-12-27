# Mexican geography is reserved for the SEPOMEX import.
SeedProgress.log('Cargando países')
[
  ['ES', 'ESP', 'España', '+34', 'es', 'EUR'], ['US', 'USA', 'Estados Unidos', '+1', 'en', 'USD'],
  ['CA', 'CAN', 'Canadá', '+1', 'en', 'CAD'], ['BR', 'BRA', 'Brasil', '+55', 'pt-BR', 'BRL']
].each do |row|
  code, alpha3, name, calling_code, language, currency = row
  Country.create_with(alpha3:, name:, calling_code:, language: Language.find_by!(code: language),
                      currency: Currency.find_by!(code: currency)).find_or_create_by!(code:)
end

# UPU addressing example: https://www.upu.int/UPU/media/upu/PostalEntitiesFiles/addressingUnit/espEn.pdf
spain = Country.find_by!(code: 'ES')

SeedProgress.log('Cargando divisiones administrativas')
province = spain.administrative_divisions.create_with(kind: 'province', name: 'Burgos').find_or_create_by!(code: 'BU')

SeedProgress.log('Cargando ciudades')
city = province.cities.create_with(time_zone: TimeZone.find_by!(identifier: 'Europe/Madrid'))
               .find_or_create_by!(name: 'Canicosa de la Sierra')

SeedProgress.log('Cargando códigos postales')
postal_code = spain.postal_codes.find_or_create_by!(code: '09692')

SeedProgress.log('Cargando tipos de asentamiento')
settlement_type = SettlementType.create_with(name: 'Barrio').find_or_create_by!(code: 'neighborhood')

SeedProgress.log('Cargando asentamientos')
Settlement.find_or_create_by!(city:, postal_code:, settlement_type:, name: 'San Roque')
