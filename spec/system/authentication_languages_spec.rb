require 'rails_helper'

RSpec.describe 'Authentication language menu', :js, type: :system do
  before do
    Language.create!(code: 'en', name: 'English', native_name: 'English', active: true)
    Language.create!(code: 'es-MX', name: 'Spanish', native_name: 'Español (México)', active: true)
    page.current_window.resize_to(390, 840)
    visit register_path
    find('button[aria-label="Idioma"]').click
  end

  it 'uses the full row for both hover and selection', :aggregate_failures do
    menu = find('#auth-languages').native.rect
    find('a[hreflang="en"]').hover
    all('#auth-languages a', count: 2).each do |item|
      expect(item.native.rect.width).to be_within(1).of(menu.width - 2)
      expect(item.native.css_value('background-color')).not_to eq('rgba(0, 0, 0, 0)')
    end
  end

  it 'places a decorative SVG before each native language name' do
    expect(page).to have_css('#auth-languages a[hreflang="es-MX"] > img:first-child[src*="/flags/mx"][alt=""]')
    expect(page).to have_css('#auth-languages a[hreflang="en"] > img:first-child[src*="/flags/us"][alt=""]')
  end

  it 'switches the mobile form and remembers the language on the next screen', :aggregate_failures do
    expect(page).to have_css('.dropdown-menu.show a.active', text: 'Español (México)')
    click_link 'English'
    expect(page).to have_css('html[lang=en]')
    find('a[href="/login"]').click
    expect(page).to have_button('Sign in')
  end
end
