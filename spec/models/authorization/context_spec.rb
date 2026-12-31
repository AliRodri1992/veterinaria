require 'rails_helper'
require_relative '../../support/workspaces'

RSpec.describe Authorization::Context do
  include_context 'with workspace grants'

  def bootstrap(password = secret)
    Platform::BootstrapSuperAdmin.call(email: account.email, password:)
  end

  def session_for_account
    session = login_as_identity(remember: false).first
    Access::Resolver.new(session).destination
    session
  end

  def other_user
    user = register_identity('second@example.org')
    user.update!(status: :active, email_verified_at: Time.current)
    user
  end

  def custom_role(tenant = company, scope = :company)
    Role.create!(company: tenant, name: 'Readers', code: 'readers', scope_type: scope, status: :active)
  end

  it 'synchronizes 19 templates idempotently and keeps custom roles independent' do
    custom_role
    expect { Authorization::Templates.install }.not_to change(RolePermission, :count)
    expect(Role.where(system_role: true).count).to eq(19)
  end

  it 'does not provision a pending identity or accept knowledge of an email' do
    expect { bootstrap }.to raise_error(ActiveRecord::RecordNotFound)
    activate_identity
    expect { bootstrap('wrong') }.to raise_error(Pundit::NotAuthorizedError)
  end

  it 'bootstraps once, revokes existing sessions and records attribution', :aggregate_failures do
    activate_identity
    previous = session_for_account
    expect(bootstrap).to eq(:created)
    expect(bootstrap).to eq(:already_initialized)
    expect(previous.reload.state).to eq(:revoked)
    expect(account).to be_super_admin
    expect(PlatformMembershipRole.first.audits.first.username).to eq('platform:bootstrap')
    expect(described_class.new(session_for_account).permissions).to match_array(Authorization::Catalog.keys('platform'))
  end

  it 'preserves the last administrator across account, membership and grant changes', :aggregate_failures do
    activate_identity
    bootstrap
    grant = PlatformMembershipRole.first
    expect(grant.destroy).to be(false)
    expect(grant.reload.update(status: :pending)).to be(false)
    expect(grant.platform_membership.destroy).to be(false)
    expect(account.update(status: :inactive)).to be(false)
    expect(grant.role.destroy).to be(false)
    expect(grant.role.update(status: :inactive)).to be(false)
  end

  it 'limits additional super administrators to explicit administrative grants' do
    activate_identity
    bootstrap
    member = PlatformMembership.create!(user: other_user, status: :active)
    manager = Authorization::Delegation.new(session_for_account)
    grant = manager.assign(member, Authorization::Administrators.template)
    expect(member.user).to be_super_admin
    manager.revoke(grant, reason: 'End of mandate')
    expect(member.user).not_to be_super_admin
  end

  it 'requires an explicit bootstrap or administrator for the first grant' do
    member = grant_space('admin')
    grant = member.assignments.build(role: Authorization::Administrators.template, status: :active)
    expect(grant).not_to be_valid
  end

  it 'restores custom roles without enabling them' do
    role = custom_role
    role.destroy!
    role.restore
    expect(role.reload).to be_inactive
  end

  it 'restores assignments pending a new approval and blocks protected roles' do
    grant_space('app')
    manager = Authorization::Delegation.new(session_for_account)
    target = company.company_memberships.create!(user: other_user, status: :active)
    grant = manager.assign(target, custom_role)
    grant.destroy!
    grant.restore
    expect(grant.reload).to be_pending
    expect { manager.assign(target, Authorization::Administrators.template) }.to raise_error(Pundit::NotAuthorizedError)
  end

  it 'rejects cross-tenant roles and implicit owner assignments', :aggregate_failures do
    parent = grant_space('app').company_membership
    wrong = custom_role(create_company('FOREIGN'))
    expect(parent.assignments.build(company:, role: wrong)).not_to be_valid
    expect(parent.assignments.build(company:, role: Role.find_by!(code: 'company_owner'))).not_to be_valid
    expect(parent.assignments.build(company:, role: Authorization::Administrators.template)).not_to be_valid
  end

  it 'rejects unknown permissions and protected codes', :aggregate_failures do
    role = custom_role
    expect(role.role_permissions.build(permission_key: 'bogus.read')).not_to be_valid
    expect(role.role_permissions.build(permission_key: 'company_roles.assign')).not_to be_valid
    expect(role.role_permissions.build(permission_key: 'branch_memberships.read')).not_to be_valid
    expect(company.roles.build(name: 'Fake', scope_type: :branch, code: 'super_admin')).not_to be_valid
    expect { Authorization::Catalog.validate('fake', 'platform', true) }.to raise_error(ArgumentError)
    expect { Authorization::Catalog.validate('fake.read', 'platform', 2) }.to raise_error(ArgumentError)
  end

  it 'denies self grants and isolates branch assignments', :aggregate_failures do
    location = grant_space('app')
    session = session_for_account
    context = described_class.new(session)
    role = custom_role(company, :branch)
    role.role_permissions.create!(permission_key: 'branch_memberships.read')
    expect { Authorization::Delegation.new(session).assign(location, role) }.to raise_error(Pundit::NotAuthorizedError)
    grant = location.assignments.create!(company:, branch:, role:, status: :active, granted_by: other_user)
    expect(context.allowed?('branch_memberships.read')).to be(true)
    grant.revoke!(actor: account, reason: 'Staff change')
    expect(context.allowed?('branch_memberships.read')).to be(false)
  end

  it 'uses a single effective company role and never authorizes another workspace', :aggregate_failures do
    parent = grant_space('app').company_membership
    assign_owner
    parent.member!
    context = described_class.new(session_for_account)
    grant = parent.assignments.create!(company:, role: Role.find_by!(code: 'company_admin'), status: :active)
    expect(context.allowed?('company_roles.update')).to be(true)
    expect(context.allowed?('platform_roles.read')).to be(false)
    expect(context.allowed?('*')).to be(false)
    grant.update!(ends_at: 1.minute.ago)
    expect(context.allowed?('company_roles.update')).to be(false)
  end

  it 'applies explicit denials before role grants and removes a revoked denial' do
    parent = grant_space('app').company_membership
    context = described_class.new(session_for_account)
    denial = parent.permission_overrides.create!(company:, effect: :deny, permission_key: 'company_roles.read',
                                                 granted_by: other_user, reason: 'Review')
    expect(context.allowed?('company_roles.read')).to be(false)
    denial.revoke!(actor: account, reason: 'Resolved')
    expect(context.allowed?('company_roles.read')).to be(true)
  end

  it 'checks the actor and time limits on exceptions', :aggregate_failures do
    grant_space('app')
    manager = Authorization::Delegation.new(session_for_account)
    target = company.company_memberships.create!(user: other_user, status: :active)
    options = { effect: :allow, reason: 'Cover', key: 'company_roles.read' }
    expect { manager.override(target, **options) }.to raise_error(ActiveRecord::RecordInvalid)
    grant = manager.override(target, **options, ends_at: 1.hour.from_now)
    expect(grant).to be_allow
    expect { manager.override(target, **options, key: 'company_roles.assign') }.to raise_error(Pundit::NotAuthorizedError)
    expect(PermissionOverride.effective(2.hours.from_now)).to be_empty
  end
end
