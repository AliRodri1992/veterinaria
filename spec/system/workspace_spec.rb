require 'rails_helper'

RSpec.describe 'Workspace interactions', :js, type: :system do
  before { visit app_dashboard_path }

  it 'filters appointments and opens the patient details' do
    find('select[aria-label="Filtrar por estado"]').select 'Pendiente'
    expect(page).to have_css('tbody tr', count: 2)
    find('button[aria-label="Ver detalle de Toby"]').click
    expect(page).to have_css('dialog[open]', text: 'Carlos Ruiz')
  end

  it 'finds rows and dismisses search results' do
    find('input[aria-label="Buscar en el panel"]').set('Luna')
    click_link 'Luna · Vacunación · 09:00'
    expect(page).to have_css('tr:target', text: 'Luna')
    expect(page).to have_no_css('.pc-results')
  end

  it 'expands the patient directory from navigation' do
    click_link 'Pacientes'
    expect(page).to have_css('#patients[open]', text: 'Carlos Ruiz')
  end

  it 'shows notifications and the profile menu' do
    find('button[aria-label="Notificaciones"]').click
    expect(page).to have_text('No tienes avisos pendientes.')
    find('button[aria-label="Mi perfil"]').click
    expect(page).to have_link('Ir al inicio')
  end
end
