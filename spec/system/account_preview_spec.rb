require 'rails_helper'

RSpec.describe 'Personal registration', type: :system do
  [[390, 840], [1366, 840]].each do |width, height|
    it "fits the registration form at #{width}px without scrolling", :js do
      page.current_window.resize_to(width, height)
      visit register_path
      expect(page).to have_button('Crear mi cuenta')
      expect(page.evaluate_script(<<~JS)).to be(true)
        document.documentElement.scrollHeight <= window.innerHeight &&
          document.documentElement.scrollWidth <= window.innerWidth
      JS
    end

    it "centers the registration header over the fields at #{width}px", :js do
      page.current_window.resize_to(width, height)
      visit register_path
      brand = find('.pc-entry-header .pc-brand').native.rect
      form = find('.pc-registration').native.rect
      expect(brand.x + (brand.width / 2.0)).to be_within(1).of(form.x + (form.width / 2.0))
      expect(find('.pc-registration h1').native.css_value('text-align')).to eq('center')
    end

    it "keeps controls in place during registration errors at #{width}px", :js do
      page.current_window.resize_to(width, height)
      visit register_path
      positions = registration_positions
      click_button 'Crear mi cuenta'
      expect(page).to have_css('.invalid-feedback', count: 5)
      expect(registration_positions).to eq(positions)
    end
  end

  it 'collects identity separately from the veterinary practice' do
    visit register_path
    expect(page).to have_field('Apellido')
    expect(page).to have_no_field('Nombre de la veterinaria')
  end

  it 'accepts passwords from a password manager' do
    visit register_path
    expect(page).to have_css('input[type=password][autocomplete=new-password]', count: 2)
    expect(page).to have_button('Crear mi cuenta')
  end

  it 'does not disclose whether an address is registered' do
    visit forgot_password_path
    fill_in 'Correo electrónico', with: 'unknown@example.org'
    click_button 'Enviar enlace de recuperación'
    expect(page).to have_text('Si la cuenta es elegible')
  end

  def registration_positions
    all('.pc-registration input, .pc-registration .pc-button', count: 6).map { |control| control.native.rect.y }
  end
end
