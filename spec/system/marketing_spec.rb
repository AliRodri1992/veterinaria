require 'rails_helper'

RSpec.describe 'PawCare marketing', :js, type: :system do
  it 'explores workflows without entering the private dashboards' do
    visit root_path
    click_button 'Pacientes'
    expect(page).to have_css('#sample-patients', text: 'Luna')
    click_button 'Portal de tutores'
    expect(page).to have_css('#sample-families', text: 'Receta médica')
  end

  it 'recommends plans with the keyboard' do
    visit pricing_path
    find('label', text: 'Consultorio').click
    expect(page).to have_css('.is-suggested h2', text: 'Básico')
    find('input:checked', visible: :all).send_keys(:right)
    expect(page).to have_css('.is-suggested h2', text: 'Profesional')
  end

  it 'opens a relevant example and goes to registration' do
    visit pricing_path
    find('label', text: 'Varias sucursales').click
    find('.is-suggested summary').click
    expect(page).to have_text('Centro y Norte')
    click_link 'Registrar mi veterinaria'
    expect(page).to have_current_path(register_path)
  end

  it 'opens one answer at a time from the keyboard' do
    visit root_path
    find('#preguntas summary', text: 'varias sucursales').send_keys(:enter)
    expect(page).to have_css('#preguntas details[open]', count: 1)
    expect(page).to have_css('#preguntas p', text: 'Empresarial')
  end

  it 'links to account recovery from the plans footer' do
    visit pricing_path
    within('footer') { click_link 'Recuperar contraseña' }
    expect(page).to have_current_path(forgot_password_path)
  end
end
