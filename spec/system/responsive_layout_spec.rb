require 'rails_helper'
require_relative '../support/workspaces'

RSpec.describe 'Responsive layouts', :js, type: :system do
  include_context 'with workspace grants'

  let(:sections) { %w[.pc-benefits .pc-offers] }

  def fits_viewport?
    page.evaluate_script('document.documentElement.scrollWidth <= window.innerWidth')
  end

  [390, 820, 1366].each do |width|
    context "with a viewport of #{width}px" do
      before { page.current_window.resize_to(width, 840) }

      it 'arranges the plans and benefits in matching columns', :aggregate_failures do
        visit root_path
        expected_rows = width < 992 ? 3 : 1
        sections.each do |section|
          cards = all("#{section} > .row > .col", count: 3)
          expect(cards.map { |card| card.native.rect.y }.uniq.size).to eq(expected_rows)
        end
        expect(fits_viewport?).to be(true)
      end

      it 'keeps the pet filter and records inside the guardian portal' do
        enter_dashboard(portal_dashboard_path)
        expect(page).to have_select('Filtrar por mascota')
        expect(fits_viewport?).to be(true)
      end

      it 'keeps the clinic directory inside the administration portal' do
        enter_dashboard(admin_dashboard_path)
        expect(page).to have_css('#clinics .table-responsive')
        expect(fits_viewport?).to be(true)
      end

      it 'keeps the clinical ledger responsive across theme changes', :aggregate_failures do
        enter_dashboard(app_dashboard_path)
        ledger = find('#agenda')
        background = ledger.native.css_value('background-color')
        expect(fits_viewport?).to be(true)
        find('.pc-switch').click
        expect(ledger.native.css_value('background-color')).not_to eq(background)
        expect(fits_viewport?).to be(true)
      end
    end
  end
end
