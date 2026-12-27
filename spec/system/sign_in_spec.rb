require 'rails_helper'

RSpec.describe 'Single account entry', type: :system do
  before { visit login_path }

  it 'never offers a dashboard or role selector' do
    expect(page).to have_no_css('a[href*="/dashboard"], select, input[type="radio"]')
    expect(page).to have_button('Iniciar sesión', disabled: true, count: 1)
  end

  it 'cannot collect credentials before sessions are implemented' do
    expect(page).to have_field('Correo electrónico', disabled: true)
    expect(page).to have_field('Contraseña', disabled: true)
  end
end
