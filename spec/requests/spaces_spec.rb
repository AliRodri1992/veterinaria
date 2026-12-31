require 'rails_helper'
require_relative '../support/workspaces'

RSpec.describe 'Workspace authorization', type: :request do
  include_context 'with workspace grants'

  def record
    account.sessions.order(:id).last
  end

  def choose(portal, **options)
    patch space_path, params: { portal:, version: record.context_version, **options }
  end

  it 'removes access when the company is suspended' do
    grant_space('app')
    sign_in_account
    company.suspended!
    expect(record.current_portal).to be_nil
    get app_dashboard_path
    expect(response).to have_http_status(:forbidden)
  end

  it 'rejects a foreign company before listing branches' do
    grant_space('app')
    sign_in_account
    get select_branch_path(company: create_company('OTHER').public_id)
    expect(response).to have_http_status(:not_found)
  end

  it 'requires authentication on all dashboards', :aggregate_failures do
    [admin_dashboard_path, app_dashboard_path, portal_dashboard_path].each do |path|
      get path
      expect(response).to redirect_to(login_path)
    end
  end

  it 'limits unassigned identities to account management', :aggregate_failures do
    activate_identity
    sign_in_account
    expect(response).to redirect_to(account_path)
    get select_portal_path
    expect(response).to redirect_to(account_path)
    get select_company_path
    expect(response).to have_http_status(:forbidden)
    choose('admin')
    expect(response).to have_http_status(:forbidden)
  end

  %w[admin portal app].each do |area|
    it "selects only the authorized #{area} workspace", :aggregate_failures do
      grant_space(area)
      sign_in_account
      expect(response).to redirect_to("/#{area}/dashboard")
      (%w[admin portal app] - [area]).each do |other|
        get "/#{other}/dashboard", params: { area: }
        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  it 'rejects stale tabs and remembers only explicit choices', :aggregate_failures do
    grant_personal_spaces
    sign_in_account
    expect(response).to redirect_to(select_portal_path)
    follow_redirect!
    expect(response.body).to include('Administración de PawCare', 'Mis mascotas')
    previous = record.context_version
    choose('portal', remember: '1')
    choose('admin', version: previous)
    expect(response).to have_http_status(:forbidden)
    expect(account.user_setting.reload.preferred_portal).to eq('portal')
  end

  it 'uses and clears a preference independently of other sessions', :aggregate_failures do
    grant_personal_spaces
    account.user_setting.update!(preferred_portal: 'admin')
    sign_in_account
    first = record
    expect(response).to redirect_to(admin_dashboard_path)
    sign_in_account
    choose('portal')
    delete space_preference_path
    expect(account.user_setting.reload.preferred_portal).to be_nil
    expect([first.reload.current_portal, record.current_portal]).to eq(%w[admin portal])
  end

  it 'clears revoked access across live devices and keeps personal access', :aggregate_failures do
    guardian = grant_space('portal')
    sign_in_account
    choose('portal', remember: '1')
    guardian.suspend!(actor: account, reason: 'Review')
    expect(record.current_portal).to be_nil
    expect(account.user_setting.reload.preferred_portal).to be_nil
    get portal_dashboard_path
    expect(response).to have_http_status(:forbidden)
    get account_path
    expect(response).to have_http_status(:ok)
  end

  it 'selects only assigned locations and persists a complete clinic context', :aggregate_failures do
    grant = grant_locations
    sign_in_account
    expect(response).to redirect_to(select_branch_path(company: company.public_id))
    follow_redirect!
    expect(response.body).to include('NORTH', branch.public_id)
    choose('app', company: company.public_id, branch: branch.public_id, remember: '1')
    expect(response).to redirect_to(app_dashboard_path)
    expect(record.access_context).to eq(account.user_setting.reload.access_context)
    grant.revoke!(actor: account, reason: 'Moved')
    expect(record.reload.current_branch_id).to be_nil
  end

  it 'excludes unassigned branches even when given a valid public identifier' do
    grant_space('app')
    sign_in_account
    choose('app', company: company.public_id, branch: create_branch('OTHER').public_id)
    expect(response).to have_http_status(:not_found)
    expect(record.current_branch_id).to eq(branch.id)
  end

  it 'selects among multiple companies without exposing unrelated tenants', :aggregate_failures do
    grant_space('app')
    add_tenant
    create_company('PRIVATE')
    sign_in_account
    expect(response).to redirect_to(select_company_path)
    follow_redirect!
    expect(response.body).to include('ACME', 'OTHER')
    expect(response.body).not_to include('PRIVATE')
  end

  it 'rechecks dates after login even without a cleanup job' do
    grant_space('app').update!(ends_at: 1.minute.from_now)
    sign_in_account
    Timecop.travel(2.minutes.from_now)
    get app_dashboard_path
    expect(response).to have_http_status(:forbidden)
  end

  def grant_personal_spaces
    grant_space('portal')
    PlatformMembership.create!(user: account, status: :active)
  end

  def grant_locations
    grant = grant_space('app')
    add_location(grant, 'NORTH')
    grant
  end

  def add_location(grant, code)
    grant.company_membership.branch_memberships.create!(company:, branch: create_branch(code), status: :active)
  end

  def add_tenant
    tenant = create_company('OTHER')
    location = tenant.branches.create!(country:, code: 'HQ', name: 'HQ', time_zone: branch.time_zone, status: :active)
    parent = tenant.company_memberships.create!(user: account, membership_type: :owner, status: :active)
    parent.branch_memberships.create!(company: tenant, branch: location, status: :active)
    tenant.active!
  end
end
