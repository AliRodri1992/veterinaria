require 'rails_helper'
require_relative '../support/identity'

RSpec.describe 'Account access screens', type: :request do
  include ActiveJob::TestHelper

  include_context 'with an identity'

  before { Rack::Attack.reset! }

  def page_body
    Capybara.string(response.body)
  end

  it 'retains the email and remember choice after a generic denial', :aggregate_failures do
    post login_path, params: { email: 'unknown@example.org', password: secret, remember: '1' }
    expect(response).to have_http_status(:unprocessable_content)
    expect(page_body).to have_field('Correo electrónico', with: 'unknown@example.org')
    expect(page_body).to have_checked_field('Recordar sesión')
    expect(page_body).to have_css('[role=alert][tabindex="-1"]', text: I18n.t('identity.invalid'))
    expect(response.body).not_to include(secret)
  end

  it 'preserves the remember choice after local validation fails' do
    post login_path, params: { email: 'test', remember: '1' }
    expect(page_body).to have_checked_field('Recordar sesión')
    expect(page_body).to have_no_css('[data-validation-alert]')
  end

  it 'sets input limits and describes new password requirements', :aggregate_failures do
    get register_path
    expect(page_body).to have_css('input[maxlength="100"]', count: 2)
    expect(page_body).to have_css('input[type=email][maxlength="254"]')
    expect(page_body).to have_css('input[aria-details=password-hint]', count: 2)
    expect(page_body).to have_css('button[aria-label="Mostrar confirmación de contraseña"]')
  end

  it 'rejects missing, malformed and invalid links before asking for a password', :aggregate_failures do
    [{}, { purpose: 'unknown', token: 'test' }, { purpose: 'recovery', token: 'bad' }].each do |query|
      get confirm_account_path, params: query
      expect(response).to have_http_status(:unprocessable_content)
      expect(page_body).to have_link('Solicitar otro enlace', href: forgot_password_path)
      expect(page_body).to have_no_css('input[type=password]')
    end
  end

  it 'rejects a recovery link that expires while the form is open', :aggregate_failures do
    token = Authentication::AccountLinks.new(:recovery).issue(activate_identity)
    get confirm_account_path, params: { purpose: 'recovery', token: }
    expect(page_body).to have_button('Restablecer contraseña')
    Timecop.travel(IdentityPolicy.limit(:reset_minutes).minutes.from_now + 1.minute) do
      post consume_account_path, params: { purpose: 'recovery', token: }
      expect(response).to have_http_status(:unprocessable_content)
      expect(page_body).to have_no_field('Contraseña')
    end
  end

  it 'keeps recovery destinations out of redirects and the result page', :aggregate_failures do
    post passwords_path, params: { email: 'missing@example.org' }
    expect(response).to redirect_to(recovery_sent_path)
    follow_redirect!
    expect(page_body).to have_content(I18n.t('identity.sent'))
    expect(page_body).to have_button('Reenviar enlace')
    expect(response.body).not_to include('missing@example.org')
  end

  it 'enforces the same cooldown for repeat requests and resends', :aggregate_failures do
    activate_identity
    Timecop.freeze do
      post passwords_path, params: { email: account.email }
      expect { post resend_recovery_path }.not_to have_enqueued_job(AccountLinkJob)
      expect { post passwords_path, params: { email: account.email } }.not_to have_enqueued_job(AccountLinkJob)
      Timecop.travel(61.seconds.from_now) { expect { post resend_recovery_path }.to have_enqueued_job(AccountLinkJob) }
    end
  end

  it 'requires a recent request in the same session', :aggregate_failures do
    get recovery_sent_path
    expect(response).to redirect_to(forgot_password_path)
    post resend_recovery_path
    expect(response).to redirect_to(forgot_password_path)
  end

  it 'renders the English login and visibility controls' do
    I18n.with_locale(:en) { get login_path }
    expect(page_body).to have_button('Sign in')
    expect(page_body).to have_css('button[aria-label="Show password"]')
  end
end
