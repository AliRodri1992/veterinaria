require 'rails_helper'
require_relative '../support/workspaces'

RSpec.describe 'Responsive layouts', :js, type: :system do
  include_context 'with workspace grants'

  let(:sections) { %w[.pc-benefits .pc-offers] }

  def fits_viewport?
    page.evaluate_script('document.documentElement.scrollWidth <= window.innerWidth')
  end

  it 'stacks the waitlist controls including the plan selector on phones' do
    page.current_window.resize_to(390, 840)
    visit root_path
    click_button 'Solicitar acceso anticipado'
    fields = all('.pc-wait-fields :is(.form-control, .form-select)', count: 6)
    expect(fields.map { |field| field.native.rect.width }.uniq.size).to eq(1)
    expect(fields.map { |field| field.native.rect.y }.uniq.size).to eq(6)
  end

  it 'gives the message its own row before the send action on phones' do
    page.current_window.resize_to(390, 840)
    enter_dashboard(app_dashboard_path)
    find('button[aria-label="Asistente IA"]').click
    dialog = find('dialog[open]')
    message = dialog.find('input[aria-label="Mensaje"]').native.rect
    send_button = dialog.find_button('Enviar').native.rect
    expect(message.width).to eq(send_button.width)
    expect(send_button.y).to be >= message.y + message.height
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
