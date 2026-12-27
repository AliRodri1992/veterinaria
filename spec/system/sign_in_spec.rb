require 'rails_helper'

RSpec.describe 'Single account entry', type: :system do
  before { visit login_path }

  it 'never offers a dashboard or role selector' do
    expect(page).to have_no_css('a[href*="/dashboard"], select, input[type="radio"], form')
    expect(page).to have_button('Iniciar sesión', disabled: true, count: 1)
  end

  it 'centres the brand and keeps the theme control in the account panel' do
    expect(page).to have_css('.pc-entry-header .pc-brand + .pc-switch')
    expect(page).to have_no_link('Volver al inicio')
  end

  it 'links to recovery information and back' do
    click_link '¿Olvidaste tu contraseña?'
    expect(page).to have_css('h1', text: 'Recuperar contraseña')
    click_link 'Volver a iniciar sesión'
    expect(page).to have_current_path(login_path)
  end

  it 'shows and masks the same password with the keyboard', :js do
    fill_in 'Contraseña', with: 'Ejemplo'
    find('[aria-label="Mostrar contraseña"]').send_keys(:space)
    expect(page).to have_css('input[type="text"]#login-password')
    find('[aria-label="Ocultar contraseña"]').send_keys(:enter)
    expect(page).to have_field('Contraseña', type: 'password', with: 'Ejemplo')
  end

  it 'clears the preview when leaving the login', :js do
    check 'Recordar sesión'
    expect(page).to have_checked_field('Recordar sesión')
    click_link '¿Olvidaste tu contraseña?'
    find('h1', text: 'Recuperar contraseña')
    page.go_back
    expect(page).to have_unchecked_field('Recordar sesión')
  end
end
