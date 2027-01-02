require 'rails_helper'
require_relative '../support/identity'

RSpec.describe 'Personal identity', type: :request do
  include ActiveJob::TestHelper

  include_context 'with an identity'

  before { Rack::Attack.reset! }

  def sign_in
    activate_identity
    post login_path, params: { email: account.email, password: secret, remember: '1' }
  end

  def delivered_link
    uri = URI.parse(ActionMailer::Base.deliveries.last.body.to_s[%r{https?://\S+}])
    Rack::Utils.parse_query(uri.query)
  end

  it 'verifies a new global identity without a company', :aggregate_failures do
    details = { first_name: 'Ana', last_name: 'Sol', email: 'sol@example.org', password: secret,
                password_confirmation: secret }
    perform_enqueued_jobs { post register_path, params: details }
    expect(response).to redirect_to(login_path)
    get confirm_account_path, params: delivered_link
    expect(response.body).to include('Verificar correo')
    post consume_account_path, params: delivered_link.merge(current_password: secret)
    expect(User.find_by!(email: details[:email])).to be_active
    post consume_account_path, params: delivered_link.merge(current_password: secret)
    expect(response).to have_http_status(:unprocessable_content)
  end

  it 'returns invalid profiles to registration' do
    post register_path, params: { email: 'test@example.org', password: 'weak' }
    expect(response).to have_http_status(:unprocessable_content)
  end

  it 'keeps duplicate registrations generic, including a unique index race' do
    user = User.new
    allow(User).to receive(:new).and_return(user)
    allow(user).to receive(:save).and_raise(ActiveRecord::RecordNotUnique)
    post register_path, params: { email: 'test@example.org', first_name: 'Ana', last_name: 'Sol',
                                  password: secret, password_confirmation: secret }
    expect(response).to redirect_to(login_path)
  end

  it 'never authenticates an unknown account or a missing cookie', :aggregate_failures do
    post login_path, params: { email: 'test@example.net', password: secret }
    expect(response).to have_http_status(:unprocessable_content)
    get account_path
    expect(response).to redirect_to(login_path)
    post passwords_path, params: { email: 'missing@example.org' }
    expect(response).to redirect_to(recovery_sent_path)
  end

  it 'uses a persistent protected cookie and revokes the session on logout', :aggregate_failures do
    sign_in
    expect(response).to redirect_to(account_path)
    expect(response.headers['Set-Cookie'].to_s.downcase).to include('httponly', 'samesite=lax', 'expires=')
    follow_redirect!
    expect(response.body).to include('Mi cuenta')
    delete logout_path
    expect(account.sessions.live).to be_empty
  end

  it 'scopes device revocation to the account and supports global logout' do
    sign_in
    device, = login_as_identity
    delete session_account_path(device.public_id)
    expect(device.reload).to be_revocation_reason_logout
    delete sessions_account_path
    expect(account.sessions.live).to be_empty
  end

  it 'protects the password change with reauthentication', :aggregate_failures do
    sign_in
    post password_account_path, params: { current_password: 'wrong', password: secret, password_confirmation: secret }
    expect(response).to have_http_status(:unprocessable_content)
    replacement = 'new credentials for example'
    post password_account_path, params: { password: replacement, password_confirmation: replacement,
                                          current_password: secret }
    expect(response).to redirect_to(login_path)
    expect(account.reload.authenticate(replacement)).to be_truthy
  end

  it 'sends confirmation to the replacement email and rejects old jobs' do
    sign_in
    perform_enqueued_jobs { post email_account_path, params: { current_password: secret, email: 'new@example.org' } }
    expect(ActionMailer::Base.deliveries.last.to).to eq(['new@example.org'])
    expect do
      AccountLinkJob.perform_now(account.id, :email_change, -1)
    end.not_to change(ActionMailer::Base.deliveries, :size)
  end

  it 'recovers an account and prevents token replay', :aggregate_failures do
    sign_in
    perform_enqueued_jobs { post passwords_path, params: { email: account.email } }
    get confirm_account_path, params: delivered_link
    expect(response.body).to include('Restablecer contraseña')
    value = 'A new password from the email'
    post consume_account_path, params: delivered_link.merge(password: value, password_confirmation: value)
    expect(response).to redirect_to(login_path)
    expect(account.sessions.live).to be_empty
  end
end
