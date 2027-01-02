require 'rails_helper'

RSpec.describe 'Authentication language menu', :js, type: :system do
  it 'switches the mobile form and remembers the language on the next screen', :aggregate_failures do
    Language.create!(code: 'en', name: 'English', native_name: 'English', active: true)
    Language.create!(code: 'es-MX', name: 'Spanish', native_name: 'Español (México)', active: true)
    page.current_window.resize_to(390, 840)
    visit register_path
    find('button[aria-label="Idioma"]').click
    expect(page).to have_css('.dropdown-menu.show a.active', text: 'Español (México)')
    click_link 'English'
    expect(page).to have_css('html[lang=en]')
    find('a[href="/login"]').click
    expect(page).to have_button('Sign in')
  end
end
