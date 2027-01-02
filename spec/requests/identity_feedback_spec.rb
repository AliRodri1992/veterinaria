require 'rails_helper'
require_relative '../support/identity'

RSpec.describe 'Identity form feedback', type: :request do
  include_context 'with an identity'

  before { Rack::Attack.reset! }

  def page_body
    Capybara.string(response.body)
  end

  def submit_recovery(token, password)
    post consume_account_path, params: { token:, purpose: 'recovery', password:, password_confirmation: password }
  end

  def sign_in
    activate_identity
    post login_path, params: { email: account.email, password: secret }
  end

  it 'links Bootstrap feedback to empty login fields without native browser validation', :aggregate_failures do
    expect { post login_path, params: { email: '', password: '' } }.not_to change(LoginAttempt, :count)
    expect(response).to have_http_status(:unprocessable_content)
    expect(page_body).to have_css('form[novalidate] input.form-control.is-invalid[aria-invalid=true]', count: 2)
    expect(page_body).to have_css('#login-email[aria-describedby="login-email-error"]')
    expect(page_body).to have_css('#login-email-error.invalid-feedback',
                                  exact_text: 'Correo electrónico no puede estar vacío.')
    expect(page_body).to have_css('#login-password-error', exact_text: 'Contraseña no puede estar vacía.')
  end

  it 'retains invalid addresses without sending a recovery request' do
    post passwords_path, params: { email: 'sin-arroba' }
    expect(page_body).to have_field('Correo electrónico', with: 'sin-arroba')
    expect(page_body).to have_css('.invalid-feedback', exact_text: 'Correo electrónico no tiene un formato válido.')
  end

  it 'shows all registration errors without reflecting passwords', :aggregate_failures do
    post register_path, params: { first_name: 'Ana', password: 'short-secret', password_confirmation: 'different' }
    expect(page_body).to have_field('Nombre', with: 'Ana')
    expect(page_body).to have_css('.invalid-feedback', count: 4)
    expect(page_body).to have_text('Apellido no puede estar vacío.')
    expect(page_body).to have_text('Contraseña debe tener al menos 15 caracteres.')
    expect(page_body).to have_text('Confirmación de contraseña no coincide con la contraseña.')
    expect(response.body).not_to include('short-secret')
  end

  it 'displays password policy rejections from the account model' do
    password = 'passwordpassword'
    post register_path, params: { first_name: 'Ana', last_name: 'Sol', email: 'new@example.org', password:,
                                  password_confirmation: password }
    expect(page_body).to have_css('#new-password-error', text: 'Contraseña debe ser segura')
  end

  it 'keeps the verification link usable when the current password is missing' do
    token = verification.issue(account)
    post consume_account_path, params: { token:, purpose: 'verification' }
    expect(page_body).to have_css('#verification-current_password-error',
                                  text: 'Contraseña actual no puede estar vacía.')
    expect(page_body).to have_css('input[name=token]', visible: :all) { |input| input.value == token }
  end

  it 'allows safe retries after a failed password reset', :aggregate_failures do
    token = Authentication::AccountLinks.new(:recovery).issue(activate_identity)
    submit_recovery(token, 'á' * 37)
    expect(page_body).to have_text('Contraseña es demasiado larga. Usa una frase más corta.')
    submit_recovery(token, 'passwordpassword')
    expect(page_body).to have_css('#new-password-error', text: 'Contraseña debe ser segura')
    submit_recovery(token, 'A different password phrase')
    expect(response).to redirect_to(login_path)
  end

  it 'shows reauthentication errors only in the submitted account form' do
    sign_in
    post email_account_path, params: { email: 'another@example.org', current_password: 'wrong' }
    expect(page_body).to have_css('details[open] .invalid-feedback', exact_text: 'Contraseña actual es incorrecta.')
    expect(page_body).to have_no_css('#change_password-current_password-error', visible: :all)
  end

  it 'opens the correct panel for blank fields and blocked passwords' do
    sign_in
    post password_account_path
    expect(page_body).to have_css('details[open] .invalid-feedback', count: 3)
    post password_account_path, params: { current_password: secret, password: 'passwordpassword',
                                          password_confirmation: 'passwordpassword' }
    expect(page_body).to have_css('details[open] #new-password-error', text: 'Contraseña debe ser segura')
  end
end
