require 'rails_helper'

RSpec.describe 'Account previews', :js, type: :system do
  def complete_practice
    fill_in 'Nombre de la veterinaria', with: 'Patitas'
    fill_in 'Nombre de la persona responsable', with: 'Ana'
    click_button 'Continuar'
  end

  it 'validates the practice and keeps it when going back' do
    visit register_path
    click_button 'Continuar'
    expect(page).to have_css('input[aria-invalid]', count: 2)
    complete_practice
    click_button 'Anterior'
    expect(page).to have_field('Nombre de la veterinaria', with: 'Patitas')
  end

  it 'previews credentials without submitting them' do
    visit register_path
    complete_practice
    fill_in 'Correo electrónico', with: 'ana@example.org'
    fill_in 'Contraseña', with: 'Ejemplo'
    find('[aria-label="Mostrar contraseña"]').click
    expect(page).to have_css('#register-password[type=text]')
    click_button 'Registrar mi veterinaria'
    expect(page).to have_text('No se creó ninguna cuenta')
  end

  it 'validates the email without claiming to send a message' do
    visit forgot_password_path
    fill_in 'Correo electrónico', with: 'patitas'
    click_button 'Enviar enlace de recuperación'
    expect(page).to have_text('Escribe un correo válido')
    fill_in 'Correo electrónico', with: 'ana@example.org'
    find('#recovery-email').send_keys(:enter)
    expect(page).to have_text('No se ha enviado ningún mensaje')
  end
end
