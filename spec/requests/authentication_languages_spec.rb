require 'rails_helper'
require_relative '../../db/seed_progress'
require_relative '../support/identity'

RSpec.describe 'Authentication languages', type: :request do
  include_context 'with an identity'

  let(:english) { Language.find_by!(code: 'en') }

  before do
    Rack::Attack.reset!
    allow(SeedProgress).to receive(:log)
    load Rails.root.join('db/seeds/locales.rb')
  end

  def document
    Capybara.string(response.body)
  end

  def expect_language_menu
    expect(document).to have_no_css('[data-theme-target]')
    expect(document).to have_css('button[aria-label="Idioma"]:not([disabled])')
    names = document.all('#auth-languages a').map { |link| link.text.strip }
    expect(names).to contain_exactly('Español (México)', 'English')
  end

  it 'lists only active native names on the three public forms', :aggregate_failures do
    [login_path, register_path, forgot_password_path].each do |path|
      get path
      expect_language_menu
      expect(document.find('a[hreflang=en]')[:href]).to eq("#{path}?locale=en")
    end
  end

  it 'keeps the recovery token and purpose when switching languages', :aggregate_failures do
    token = Authentication::AccountLinks.new(:recovery).issue(activate_identity)
    get confirm_account_path, params: { purpose: 'recovery', token: }
    expect_language_menu
    get document.find('a[hreflang=en]')[:href]
    expect(document).to have_field('token', type: 'hidden', with: token, visible: :all)
    expect(document).to have_css('html[lang=en]')
  end

  it 'preserves the selection through validation and navigation', :aggregate_failures do
    get login_path, params: { locale: 'en' }
    expect(document).to have_css('a[aria-current=true]', text: 'English')
    post passwords_path, params: { email: '' }
    expect(document).to have_css('.invalid-feedback', text: 'Email address is required.')
    expect(document.find('a[hreflang="es-MX"]')[:href]).to eq("#{forgot_password_path}?locale=es-MX")
    get register_path
    expect(document).to have_css('html[lang=en]')
  end

  it 'respects deactivation even on reseeding or requesting a saved language', :aggregate_failures do
    get login_path, params: { locale: 'en' }
    english.update!(active: false)
    load Rails.root.join('db/seeds/locales.rb')
    get login_path, params: { locale: 'en' }
    expect(document).to have_button('Iniciar sesión')
    expect(document).to have_no_css('a[hreflang=en]')
  end

  it 'keeps sign-in available when the catalog is empty', :aggregate_failures do
    Language.active.each { |language| language.update!(active: false) }
    get login_path, params: { locale: 'unknown' }
    expect(document).to have_css('button[aria-label="Idioma"][disabled]')
    expect(document).to have_button('Iniciar sesión')
  end
end
