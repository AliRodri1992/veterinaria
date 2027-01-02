require 'rails_helper'

RSpec.describe 'Early access dialog', :js, type: :system do
  before { Rack::Attack.reset! }

  def control_offsets
    page.evaluate_script(<<~JS)
      Array.from(document.querySelectorAll('.pc-wait-fields :is(.form-control, .form-check-input, .form-select, button)'),
        control => control.getBoundingClientRect().top - control.form.getBoundingClientRect().top)
    JS
  end

  it 'focuses the first invalid control without moving the other controls', :aggregate_failures do
    visit root_path
    click_button 'Solicitar acceso anticipado'
    positions = control_offsets
    within('dialog[open]') { click_button 'Unirme a la lista de espera' }
    expect(page).to have_css('#waitlist-full_name.is-invalid:focus')
    expect(control_offsets).to eq(positions)
    fill_in 'Nombre completo', with: 'Ana'
    expect(page).to have_no_css('#waitlist-full_name-error')
    expect(control_offsets).to eq(positions)
  end

  def submit_request
    within('dialog[open]') do
      expect(page).to have_select('Plan de interés (opcional)', selected: 'Profesional')
      fill_in 'Nombre completo', with: 'Ana Luna'
      fill_in 'Nombre de la veterinaria', with: 'Vet Norte'
      fill_in 'Correo electrónico', with: 'ana@example.org'
      check 'consent'
      click_button 'Unirme a la lista de espera'
      expect(page).to have_text('Gracias por tu interés')
      click_button 'Entendido'
    end
  end

  it 'prefills the selected plan, submits through Turbo and resets on close', :aggregate_failures do
    visit root_path
    find('.is-suggested').click_button 'Me interesa este plan'
    submit_request
    click_button 'Solicitar acceso anticipado'
    expect(page).to have_field('Nombre completo', with: '')
    expect(page).to have_select('Plan de interés (opcional)', selected: 'Por definir')
  end
end
