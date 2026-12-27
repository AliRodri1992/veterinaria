SeedProgress.log('Cargando categorías y unidades de medida')
[
  ['mass', 'Masa',
   [['kg', 'Kilogramo', 'kg', 1], ['g', 'Gramo', 'g', '0.001'], ['mg', 'Miligramo', 'mg', '0.000001']]],
  ['volume', 'Volumen', [['l', 'Litro', 'L', 1], ['ml', 'Mililitro', 'mL', '0.001']]],
  ['length', 'Longitud', [['m', 'Metro', 'm', 1], ['cm', 'Centímetro', 'cm', '0.01']]],
  ['temperature', 'Temperatura', [['c', 'Celsius', '°C', 1], ['k', 'Kelvin', 'K', 1, '-273.15']]]
].each do |code, name, units|
  SeedProgress.log("Cargando unidades de #{name.downcase}")
  category = MeasurementCategory.create_with(name:).find_or_create_by!(code:)
  units.each do |row|
    unit_code, unit_name, symbol, factor, offset = row
    category.units_of_measure.create_with(name: unit_name, symbol:, factor:, offset: offset || 0)
            .find_or_create_by!(code: unit_code)
  end
end
