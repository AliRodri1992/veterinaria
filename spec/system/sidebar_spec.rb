require 'rails_helper'
require_relative '../support/workspaces'

RSpec.describe 'PawCare sidebar', :js, type: :system do
  include_context 'with workspace grants'

  let(:toggle) { find('[aria-controls="workspace-menu"]') }

  %i[app_dashboard_path portal_dashboard_path admin_dashboard_path].each do |route|
    it "keeps the navigation visible at 72px on #{route}", :aggregate_failures do
      page.current_window.resize_to(1366, 860)
      enter_dashboard(public_send(route))
      toggle.click
      expect(find('.pc-sidebar').native.rect.width).to eq(72)
      expect(page).to have_css('.pc-sidebar nav a svg', count: 4)
      toggle.click
      expect(find('.pc-sidebar').native.rect.width).to eq(280)
    end
  end

  it 'opens a section from compact mode even if its group was closed', :aggregate_failures do
    page.current_window.resize_to(1280, 850)
    enter_dashboard(app_dashboard_path)
    find('.pc-sidebar summary').click
    toggle.click
    find('a[title="Agenda"]').click
    expect(page).to have_css('.pc-compact a[aria-current="location"][title="Agenda"]')
    expect(page).to have_css('#patients summary', text: 'Pacientes')
    toggle.click
    expect(page).to have_no_css('.pc-sidebar details[open]')
  end

  it 'opens and closes a separate drawer on phones', :aggregate_failures do
    page.current_window.resize_to(390, 840)
    enter_dashboard(app_dashboard_path)
    toggle.click
    expect(page).to have_css('.pc-drawer .pc-sidebar', text: 'Clínica Centro')
    click_link 'Pacientes'
    expect(page).to have_no_css('.pc-sidebar')
    expect(page).to have_css('#patients[open]')
  end
end
