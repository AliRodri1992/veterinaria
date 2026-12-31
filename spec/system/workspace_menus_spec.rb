require 'rails_helper'
require_relative '../support/workspaces'

RSpec.describe 'PawCare toolbar layout', :js, type: :system do
  include_context 'with workspace grants'

  shared_examples 'a readable menu' do |label|
    it "keeps #{label} inside the viewport with large targets", :aggregate_failures do
      find("button[aria-label='#{label}']").click
      menu = find('.pc-menu.show')
      expect(menu.native.rect.x).to be >= 0
      expect(menu.native.rect.x + menu.native.rect.width).to be <= page.evaluate_script('window.innerWidth')
      expect(menu.native.rect.width).to be >= 280
      expect(menu.all('.dropdown-item', minimum: 2).map { |item| item.native.rect.height }.min).to be >= 48
      panel = find('#agenda')
      expect(menu.native.css_value('background-color')).to eq(panel.native.css_value('background-color'))
    end
  end

  [390, 1366].each do |width|
    context "with a viewport of #{width}px" do
      before do
        page.current_window.resize_to(width, 840)
        enter_dashboard(app_dashboard_path)
        find('.pc-switch').click if width == 390
      end

      it 'keeps the clinical summary compact and both actions readable', :aggregate_failures do
        summary = find('.pc-day-summary')
        expect(find('.pc-clinic-heading').native.rect.height).to be < 180
        expect(summary.native.rect.height).to be < 235
        expect(summary.all('a', count: 2).map { |link| link.native.rect.height }.max).to be <= 50
        expect(page.evaluate_script('document.documentElement.scrollWidth <= window.innerWidth')).to be(true)
      end

      it_behaves_like 'a readable menu', 'Idioma'
      it_behaves_like 'a readable menu', 'Mi perfil'
    end
  end
end
