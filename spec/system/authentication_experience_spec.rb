require 'rails_helper'

RSpec.describe 'Account form interaction', :js, type: :system do
  before { Rack::Attack.reset! }

  [390, 1366].each do |width|
    it "keeps the rejected sign-in stable at #{width}px", :aggregate_failures do
      page.current_window.resize_to(width, 840)
      visit login_path
      fill_in 'Correo electrónico', with: 'unknown@example.org'
      fill_in 'Contraseña', with: 'Example only'
      check 'Recordar sesión'
      position = find_button('Iniciar sesión').native.rect.y
      click_button 'Iniciar sesión'
      expect(page).to have_css('[data-validation-alert]:focus')
      expect(find_button('Iniciar sesión').native.rect.y).to eq(position)
      expect(page).to have_checked_field('Recordar sesión')
    end
  end

  it 'updates the guidance for short, matching and oversized phrases', :aggregate_failures do
    visit register_path
    fill_in 'Contraseña', with: 'abc'
    expect(page).to have_css('.pc-password-progress', text: 'Muy corta')
    fill_in 'Contraseña', with: 'Una frase de ejemplo larga'
    fill_in 'Confirmación de contraseña', with: 'Una frase de ejemplo larga'
    expect(page).to have_css('.pc-password-match', text: 'Coinciden')
    fill_in 'Contraseña', with: 'á' * 37
    expect(page).to have_css('.pc-password-progress', text: 'Acorta la frase')
    expect(page).to have_css('.pc-password-match', text: 'No coinciden')
  end

  it 'reserves feedback for guidance and reveals three segments only while typing', :aggregate_failures do
    visit register_path
    expect(page).to have_no_css('[role=meter]')
    position = find_button('Crear mi cuenta').native.rect.y
    fill_in 'Contraseña', with: 'Una frase de ejemplo larga'
    expect(page).to have_css('[role=meter][aria-valuenow="3"] span', count: 3)
    fill_in 'Contraseña', with: ''
    expect(page).to have_no_css('[role=meter]')
    expect(find_button('Crear mi cuenta').native.rect.y).to eq(position)
  end

  it 'reveals only the selected confirmation field by keyboard' do
    visit register_path
    find('[aria-label="Mostrar confirmación de contraseña"]').send_keys(:space)
    expect(page).to have_css('#new-password_confirmation[type=text]')
    expect(page).to have_css('#new-password[type=password]')
  end

  it 'disables resend during the waiting period' do
    visit forgot_password_path
    fill_in 'Correo electrónico', with: 'unknown@example.org'
    click_button 'Enviar enlace de recuperación'
    expect(page).to have_button('Reenviar enlace', disabled: true)
    expect(page).to have_link('Usar otro correo', href: forgot_password_path)
  end
end
