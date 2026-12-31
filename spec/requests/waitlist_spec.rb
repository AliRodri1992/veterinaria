require 'rails_helper'
require_relative '../support/workspaces'

RSpec.describe 'Waitlist', type: :request do
  include_context 'with workspace grants'
  include ActiveJob::TestHelper

  let(:fields) { { full_name: ' Ana Luna ', email: 'Ana@Example.mx', clinic: 'Vet Sur', plan: 'Básico' } }
  let(:entry) { WaitlistEntry.create!(fields.merge(consented_at: Time.current, notice_version: 'test')) }
  let(:detail) { admin_waitlist_entry_path(entry.public_id) }

  def administrator
    activate_identity
    Platform::BootstrapSuperAdmin.call(email: account.email, password: secret)
    sign_in_account
  end

  def change_status(status, version: entry.reload.lock_version)
    patch detail, params: { status:, version:, note: 'Nota de prueba', context: account.sessions.last.context_version }
  end

  def submit(**extra)
    post waitlist_path, params: { waitlist_entry: fields, consent: '1' }.merge(extra)
  end

  it 'confirms only the initial request without creating any account', :aggregate_failures do
    expect { perform_enqueued_jobs { submit } }.not_to change(User, :count)
    expect(ActionMailer::Base.deliveries.last.to).to eq(['ana@example.mx'])
    expect(response.body).to include('Gracias')
    expect { submit(waitlist_entry: fields.merge(email: 'ana@example.mx', clinic: 'Otra')) }
      .not_to change(WaitlistEntry, :count)
    expect(WaitlistEntry.last.clinic).to eq('Vet Sur')
  end

  it 'rejects invalid fields and missing consent' do
    submit(consent: '0', waitlist_entry: fields.merge(branches: -1, plan: 'Otro'))
    expect(response).to have_http_status(:unprocessable_content)
    expect(response.body).to include('aviso de privacidad', 'is-invalid', 'Ana Luna')
  end

  it 'ignores bots and throttles repeated submissions' do
    expect { 6.times { submit(website: 'spam') } }.not_to change(WaitlistEntry, :count)
    expect(response).to have_http_status(:too_many_requests)
  end

  it 'keeps the campaign closed without an approved notice when disabled' do
    allow(Waitlist::Campaign).to receive(:open?).and_return(false)
    submit
    expect(response).to have_http_status(:not_found)
    get root_path
    expect(response.body).not_to include('Solicitar acceso anticipado')
  end

  it 'denies platform members without an assigned permission' do
    grant_space('admin')
    sign_in_account
    get admin_waitlist_entries_path
    expect(response).to have_http_status(:forbidden)
    expect(WaitlistEntryPolicy::Scope.new(Authorization::Context.new(account.sessions.last), WaitlistEntry).resolve)
      .to be_empty
  end

  it 'denies a clinic access to contact data' do
    grant_space('app')
    sign_in_account
    get export_admin_waitlist_entries_path(format: :csv)
    expect(response).to have_http_status(:forbidden)
    patch detail, params: { status: 'invited' }
    expect(response).to have_http_status(:forbidden)
  end

  it 'filters the dashboard and records contacts', :aggregate_failures do
    administrator
    change_status('contacted')
    today = Date.current.iso8601
    get admin_waitlist_entries_path,
        params: { search: 'sur', from: today, to: today, plan: 'Básico', status: 'contacted' }
    expect(response.body).to include('Vet Sur')
    get detail
    expect(response.body).to include('Nota de prueba')
    expect(entry.audits.last.user).to eq(account)
  end

  it 'exports the filtered rows without spreadsheet formulas' do
    administrator
    entry.update!(clinic: '=1+2')
    get export_admin_waitlist_entries_path(format: :csv)
    expect(response.body).to include("'=1+2")
    get export_admin_waitlist_entries_path(format: :xlsx)
    expect(response.body).to start_with('PK')
  end

  it 'rejects invalid dates and stale updates' do
    administrator
    get admin_waitlist_entries_path, params: { from: 'invalid' }
    expect(response).to redirect_to(admin_waitlist_entries_path)
    change_status('contacted', version: 42)
    expect(entry.reload).to be_registered
  end

  it 'delivers a time-limited invitation and renders the real dashboard link', :aggregate_failures do
    administrator
    get admin_dashboard_path
    expect(response.body).to include(admin_waitlist_entries_path)
    perform_enqueued_jobs { change_status('invited') }
    expect(ActionMailer::Base.deliveries.last.body.to_s).to include('/early-access?token=')
    expect(entry.reload).to be_invited
    expect(WaitlistMailer.invite(entry, 'obsolete').message).to be_a(ActionMailer::Base::NullMail)
  end

  it 'redeems once without giving access to real records', :aggregate_failures do
    entry.update!(status: 'invited', invitation: SecureRandom.uuid)
    token = entry.generate_token_for(:invitation)
    get early_access_path(token:)
    expect(response.body).to include('Activar vista previa')
    post early_access_path, params: { token: }
    follow_redirect!
    expect(response.body).to include('Clínica Centro')
    expect(entry.reload).to be_enabled
    post early_access_path, params: { token: }
    expect(response).to have_http_status(:gone)
  end

  it 'refuses cancelled invitations and forged access changes' do
    administrator
    change_status('enabled')
    expect(entry.reload).to be_registered
    change_status('cancelled')
    get early_access_path(token: entry.reload.generate_token_for(:invitation))
    expect(response).to have_http_status(:gone)
  end
end
