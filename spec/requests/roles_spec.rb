require 'rails_helper'
require_relative '../support/workspaces'

RSpec.describe 'Role management', type: :request do
  include_context 'with workspace grants'

  def login(area)
    grant_space(area)
    sign_in_account
  end

  def version
    account.sessions.last.context_version
  end

  def create_role
    post roles_path, params: { name: 'Reception', code: 'reception', scope_type: 'company', version: }
    Role.find_by!(code: 'reception')
  end

  def change(role, keys, lock_version: role.lock_version)
    patch role_path(role.public_id), params: { version:, status: 'active', lock_version:, keys: }
  end

  it 'denies tutors and unassigned platform members' do
    login('portal')
    get roles_path
    expect(response).to have_http_status(:forbidden)
    expect(RolePolicy::Scope.new(Authorization::Context.new(account.sessions.last), Role).resolve).to be_empty
  end

  it 'shows the platform catalog without clinical roles' do
    activate_identity
    Platform::BootstrapSuperAdmin.call(email: account.email, password: secret)
    sign_in_account
    get roles_path
    expect(response.body).to include('Super admin')
    expect(response.body).not_to include('Veterinarian')
  end

  it 'creates a local role and synchronizes switches with optimistic locking', :aggregate_failures do
    login('app')
    role = create_role
    get roles_path
    expect(response.body).to include('Reception', 'role="switch"')
    change(role, ['company_roles.read'])
    expect(role.keys).to eq(['company_roles.read'])
    change(role, [], lock_version: 0)
    expect(flash[:alert]).to be_present
    change(role.reload, [])
    expect(role.keys).to be_empty
  end

  it 'renders model errors inline and retains the role draft', :aggregate_failures do
    login('app')
    post roles_path, params: { name: '', code: 'bad code', scope_type: 'branch', version: }
    draft = Capybara.string(response.body)
    expect(response).to have_http_status(:unprocessable_content)
    expect(draft).to have_css('details[open] form[novalidate] .invalid-feedback', count: 2)
    expect(draft).to have_text('Nombre del rol no puede estar vacío.')
    expect(draft).to have_field('Código interno', with: 'bad code')
    expect(draft).to have_select('Ámbito', selected: 'Sucursal')
  end

  it 'rejects submissions from a previous workspace' do
    login('app')
    post roles_path, params: { code: 'old', name: 'Old', scope_type: 'company', version: 'stale' }
    expect(response).to have_http_status(:forbidden)
    expect(Role.exists?(code: 'old')).to be(false)
  end

  it 'rejects crafted administrative switches and changes to templates' do
    login('app')
    change(create_role, ['platform_roles.assign'])
    expect(response).to have_http_status(:forbidden)
    change(Role.find_by!(code: 'company_owner'), [])
    expect(response).to have_http_status(:forbidden)
  end
end
