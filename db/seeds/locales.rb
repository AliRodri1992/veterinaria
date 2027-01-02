SeedProgress.log('Cargando idiomas')
languages = [
  ['es-MX', 'Mexican Spanish', 'Español (México)'],
  ['es', 'Spanish', 'Español'],
  ['en', 'English', 'English'],
  ['pt-BR', 'Brazilian Portuguese', 'Português (Brasil)']
].to_h do |code, name, native_name|
  active = I18n.available_locales.map(&:to_s).include?(code)
  [code, Language.create_with(name:, native_name:, active:).find_or_create_by!(code:)]
end

SeedProgress.log('Cargando espacios de nombres de traducción')
namespace = TranslationNamespace.create_with(name: 'Unidades').find_or_create_by!(code: 'units')

SeedProgress.log('Cargando traducciones')
{ 'es-MX' => 'Kilogramo', 'es' => 'Kilogramo', 'en' => 'Kilogram', 'pt-BR' => 'Quilograma' }.each do |code, value|
  namespace.translations.create_with(value:).find_or_create_by!(language: languages.fetch(code), key: 'kg')
end
