require 'rails_helper'

RSpec.describe 'PawCare marketing', :js, type: :system do
  it 'identifies the example data on the single landing page' do
    visit root_path
    expect(page).to have_text('Datos ficticios')
    expect(page).to have_css('h1', count: 1)
  end

  it 'explores workflows without entering the private dashboards' do
    visit root_path
    click_button 'Pacientes'
    expect(page).to have_css('#sample-patients', text: 'Luna')
    click_button 'Portal de tutores'
    expect(page).to have_css('#sample-families', text: 'Receta médica')
  end

  it 'navigates to the proposed plans without leaving the page' do
    visit root_path
    click_link 'Conocer planes'
    expect(page).to have_current_path(%r{/#planes\z}, url: true)
    expect(page).to have_css('#planes', text: 'Los precios y la contratación aún no están disponibles.')
  end

  it 'recommends plans with the keyboard' do
    visit root_path
    find('label', text: 'Consultorio').click
    expect(page).to have_css('.is-suggested h3', text: 'Básico')
    find('input:checked', visible: :all).send_keys(:right)
    expect(page).to have_css('.is-suggested h3', text: 'Profesional')
  end

  it 'opens a relevant example and goes to registration' do
    visit pricing_path
    find('label', text: 'Varias sucursales').click
    find('.is-suggested summary').click
    expect(page).to have_text('Centro y Norte')
    click_link 'Crear mi cuenta'
    expect(page).to have_current_path(register_path)
  end

  it 'opens one answer at a time from the keyboard' do
    visit root_path
    find('#preguntas summary', text: 'varias sucursales').send_keys(:enter)
    expect(page).to have_css('#preguntas details[open]', count: 1)
    expect(page).to have_css('#preguntas p', text: 'Empresarial')
  end

  it 'links to account recovery from the landing footer' do
    visit root_path
    within('footer') { click_link 'Recuperar contraseña' }
    expect(page).to have_current_path(forgot_password_path)
  end
end
