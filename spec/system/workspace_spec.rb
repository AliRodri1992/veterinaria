require 'rails_helper'
require_relative '../support/workspaces'

RSpec.describe 'Workspace interactions', :js, type: :system do
  include_context 'with workspace grants'

  before { enter_dashboard(app_dashboard_path) }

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
    expect(page).to have_css('dialog[open] .pc-notice', count: 3)
    find('dialog[open] button[aria-label="Cerrar"]').click
    find('button[aria-label="Mi perfil"]').click
    expect(page).to have_link('Ir al inicio')
  end

  it 'opens the same detail from the upcoming appointment card' do
    find('.pc-clinic-visit', text: 'Luna').click
    expect(page).to have_css('dialog[open]', text: 'Ana López')
  end

  it 'clears the badge after reading all notifications' do
    find('button[aria-label="Notificaciones"]').click
    3.times { first('.pc-notice').click }
    expect(page).to have_text('No tienes avisos pendientes.')
    expect(page).to have_no_css('.pc-count')
  end

  it 'remembers the preferred language' do
    find('button[aria-label="Idioma"]').click
    click_button 'English'
    page.refresh
    expect(page).to have_css('[aria-label="Idioma"]', text: 'EN')
    find('button[aria-label="Idioma"]').click
    expect(page).to have_css('button[aria-pressed="true"]', text: 'English', count: 1)
  end

  it 'shows and clears local feedback without moving the submit button', :aggregate_failures do
    find('button[aria-label="Asistente IA"]').click
    dialog = find('dialog[open]')
    button = dialog.find_button('Enviar')
    position = button.native.rect.y
    button.click
    expect(dialog).to have_css('.invalid-feedback', text: 'Mensaje no puede estar vacío.')
    expect(button.native.rect.y).to eq(position)
    dialog.find('input[aria-label="Mensaje"]').set('Pendientes')
    expect(dialog).to have_no_css('.invalid-feedback')
    expect(button.native.rect.y).to eq(position)
  end

  it 'shows pending appointments in the demo assistant' do
    find('button[aria-label="Asistente IA"]').click
    within('dialog[open]') do
      find('input[aria-label="Mensaje"]').set('Pendientes')
      click_button 'Enviar'
      expect(page).to have_text('Toby · Revisión')
      expect(page).to have_text('Bruno · Desparasitación')
    end
  end
end
