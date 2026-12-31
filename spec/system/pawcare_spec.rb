require 'rails_helper'
require_relative '../support/workspaces'

RSpec.describe 'PawCare themes', :js, type: :system do
  include_context 'with workspace grants'

  it 'persists the selected theme through navigation and reload' do
    visit root_path
    find('.pc-switch[aria-pressed]')
    mode = find('html')['data-bs-theme'] == 'dark' ? 'light' : 'dark'
    find('.pc-switch').click
    click_link 'Iniciar sesión'
    expect(page).to have_current_path(login_path)
    page.refresh
    expect(page).to have_css("html[data-bs-theme='#{mode}'] .pc-sign-in", text: 'Iniciar sesión')
  end

  it 'filters the entire demo by pet' do
    enter_dashboard(portal_dashboard_path)
    select 'Milo', from: 'Filtrar por mascota'
    click_button 'Filtrar'
    expect(page).to have_no_css('#appointments', text: 'Luna')
    expect(page).to have_css('#records', text: 'Milo · Receta médica')
  end

  it 'marks the selected portal section' do
    enter_dashboard(portal_dashboard_path)
    click_link 'Mis citas'
    expect(page).to have_css('a[aria-current="location"]', text: 'Mis citas')
  end
end
