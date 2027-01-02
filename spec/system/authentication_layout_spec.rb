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
