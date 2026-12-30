require 'rails_helper'

RSpec.describe 'Personal registration', type: :system do
  it 'collects identity separately from the veterinary practice' do
    visit register_path
    expect(page).to have_field('Apellido')
    expect(page).to have_no_field('Nombre de la veterinaria')
  end

  it 'accepts passwords from a password manager' do
    visit register_path
    expect(page).to have_css('input[type=password][autocomplete=new-password]', count: 2)
    expect(page).to have_button('Crear mi cuenta')
  end

  it 'does not disclose whether an address is registered' do
    visit forgot_password_path
    fill_in 'Correo electrónico', with: 'unknown@example.org'
    click_button 'Enviar enlace de recuperación'
    expect(page).to have_text('Si la cuenta es elegible')
  end
end
