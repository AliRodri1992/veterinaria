require 'rails_helper'

RSpec.describe 'Single account entry', type: :system do
  before { visit login_path }

  it 'never offers a dashboard or role selector' do
    expect(page).to have_no_css('a[href*="/dashboard"], select, input[type="radio"]')
    expect(page).to have_button('Iniciar sesión', disabled: false, count: 1)
  end

  it 'keeps the language selector outside the centered account panel' do
    expect(page).to have_css('.pc-language + .pc-auth .pc-entry-header .pc-brand')
    expect(page).to have_no_link('Volver al inicio')
  end

  it 'links to recovery information and back' do
    click_link '¿Olvidaste tu contraseña?'
    expect(page).to have_css('h1', text: 'Recuperar contraseña')
    click_link 'Volver a iniciar sesión'
    expect(page).to have_current_path(login_path)
  end

  it 'focuses the first error and clears only the field being edited', :aggregate_failures, :js do
    click_button 'Iniciar sesión'
    expect(page).to have_css('#login-email.is-invalid:focus')
    expect(page).to have_css('.invalid-feedback', text: 'Correo electrónico no puede estar vacío.')
    fill_in 'Correo electrónico', with: 'ana@example.org'
    expect(page).to have_no_css('#login-email-error')
    expect(page).to have_css('#login-password-error', text: 'Contraseña no puede estar vacía.')
  end

  it 'shows and masks the same password with the keyboard', :js do
    fill_in 'Contraseña', with: 'Ejemplo'
    find('[aria-label="Mostrar contraseña"]').send_keys(:space)
    expect(page).to have_css('input[type="text"]#login-password')
    find('[aria-label="Ocultar contraseña"]').send_keys(:enter)
    expect(page).to have_field('Contraseña', type: 'password', with: 'Ejemplo')
  end

  it 'clears the form when leaving the login', :js do
    check 'Recordar sesión'
    expect(page).to have_checked_field('Recordar sesión')
    click_link '¿Olvidaste tu contraseña?'
    find('h1', text: 'Recuperar contraseña')
    page.go_back
    expect(page).to have_unchecked_field('Recordar sesión')
  end
end
