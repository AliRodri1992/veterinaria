require 'rails_helper'
require_relative '../support/workspaces'

RSpec.describe 'Workspace selection', type: :system do
  include_context 'with workspace grants'

  before do
    grant_space('app')
    Guardian.create!(user: account, status: :active)
    visit login_path
    fill_in 'Correo electrónico', with: account.email
    fill_in 'Contraseña', with: secret
    click_button 'Iniciar sesión'
  end

  it 'navigates authorized workspaces and saves a branch preference', :aggregate_failures do
    expect(page).to have_no_text('Administración de PawCare')
    click_link 'Mi veterinaria'
    click_link 'ACME'
    check 'Recordar mi elección'
    click_button 'Clínica Centro'
    expect(page).to have_current_path(app_dashboard_path)
    expect(account.user_setting.reload.preferred_branch).to eq(branch)
    click_link 'Cambiar de espacio'
    click_button 'Mis mascotas'
    expect(page).to have_current_path(portal_dashboard_path)
  end
end
