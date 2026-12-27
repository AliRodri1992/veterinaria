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
end
