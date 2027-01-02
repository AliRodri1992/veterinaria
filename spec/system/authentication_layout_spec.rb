require 'rails_helper'
require_relative '../support/identity'

RSpec.describe 'Authentication layout', :js, type: :system do
  before { Rack::Attack.reset! }

  shared_examples 'a stable account form' do |errors|
    [390, 1366].each do |width|
      it "centers the header over the fields at #{width}px" do
        open_form(width)
        brand = find('.pc-entry-header .pc-brand').native.rect
        form = find('.pc-auth-form').native.rect
        expect(brand.x + (brand.width / 2.0)).to be_within(1).of(form.x + (form.width / 2.0))
        expect(find('.pc-auth-form h1').native.css_value('text-align')).to eq('center')
      end

      it "positions the language button in the screen corner at #{width}px" do
        open_form(width)
        button = find('.pc-language button').native.rect
        right = page.evaluate_script('window.innerWidth') - button.x - button.width
        expect(button.y).to be_between(12, 24)
        expect(right).to be_between(19, 25)
      end

      it "fits the form without scrolling at #{width}px" do
        open_form(width)
        expect(page).to have_css('.pc-sign-in .pc-button')
        expect(page.evaluate_script(<<~JS)).to be(true)
          document.documentElement.scrollHeight <= window.innerHeight &&
            document.documentElement.scrollWidth <= window.innerWidth
        JS
      end

      it "keeps the controls in place during validation at #{width}px" do
        open_form(width)
        positions = control_positions
        find('.pc-sign-in .pc-button').click
        expect(page).to have_css('.invalid-feedback', count: errors)
        expect(control_positions).to eq(positions)
      end
    end
  end

  context 'with registration' do
    let(:form_path) { register_path }

    [390, 1366].each do |width|
      it "keeps icons and separates two-line feedback from the action at #{width}px", :aggregate_failures do
        open_form(width)
        expect(page).to have_css('.pc-registration-names svg', count: 2)
        fill_in 'Contraseña', with: 'abc'
        fill_in 'Confirmación de contraseña', with: 'xyz'
        click_button 'Crear mi cuenta'
        error = find('#new-password_confirmation-error').native.rect
        expect(find_button('Crear mi cuenta').native.rect.y - error.y - error.height).to be >= 12
        expect(page).to have_no_css('.pc-password-guide')
      end
    end

    it 'stacks full-width name fields on phones', :aggregate_failures do
      open_form(390)
      first, last = all('.pc-registration-names .pc-credential', count: 2).map { |field| field.native.rect }
      email = find('.pc-registration > .pc-auth-field .pc-credential').native.rect
      expect(last.y).to be >= first.y + first.height
      expect([first.width, last.width]).to eq([email.width, email.width])
    end

    it 'keeps both name fields on the same row from the small breakpoint' do
      open_form(576)
      names = all('.pc-registration-names input', count: 2)
      expect(names.map { |field| field.native.rect.y }.uniq.size).to eq(1)
    end

    it 'fits both actions beside each other on a short landscape screen', :aggregate_failures do
      visit form_path
      chrome = page.evaluate_script('window.outerHeight - window.innerHeight')
      page.current_window.resize_to(844, 390 + chrome)
      click_button 'Crear mi cuenta'
      expect(page).to have_css('.invalid-feedback', count: 5)
      button = find_button('Crear mi cuenta').native.rect
      link = find_link('Iniciar sesión').native.rect
      expect(link.y).to be_between(button.y, button.y + button.height)
      expect(page.evaluate_script('document.documentElement.scrollHeight <= window.innerHeight')).to be(true)
    end

    it_behaves_like 'a stable account form', 5
  end

  context 'with sign-in' do
    let(:form_path) { login_path }

    it_behaves_like 'a stable account form', 2
  end

  context 'with password recovery' do
    let(:form_path) { forgot_password_path }

    it_behaves_like 'a stable account form', 1
  end

  context 'with password reset' do
    include_context 'with an identity'

    let(:token) { Authentication::AccountLinks.new(:recovery).issue(activate_identity) }
    let(:form_path) { confirm_account_path(purpose: 'recovery', token:) }

    it_behaves_like 'a stable account form', 2
  end

  def open_form(width)
    page.current_window.resize_to(width, 840)
    visit form_path
  end

  def control_positions
    all('.pc-auth-field input, .pc-sign-in .pc-button', minimum: 2).map { |control| control.native.rect.y }
  end
end
