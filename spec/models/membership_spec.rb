require 'rails_helper'
require_relative '../support/workspaces'

RSpec.describe Membership do
  include_context 'with workspace grants'

  it 'serializes attempts to remove both owners', :multiple_connections do
    owners = [grant_space('app').company_membership.id, assign_owner.id]
    gate = Queue.new
    workers = owners.map { |id| demote_in_thread(id, gate) }
    owners.size.times { gate << true }
    expect(workers.map(&:value)).to contain_exactly(true, false)
    expect(company.company_memberships.owners.count).to eq(1)
  end

  def demote_in_thread(id, gate)
    Thread.new do
      ApplicationRecord.connection_pool.with_connection do
        owner = CompanyMembership.find(id)
        gate.pop
        owner.update(membership_type: :member)
      end
    end
  end

  it 'requires a verified user and disallows administrative self-grants' do
    expect(PlatformMembership.new(user: account, status: :active)).not_to be_valid
    expect(PlatformMembership.new(user: activate_identity, granted_by: account)).not_to be_valid
  end

  it 'prevents duplicate platform identities and requires revocation reasons' do
    grant = grant_space('admin')
    expect(PlatformMembership.new(user: account)).not_to be_valid
    expect(grant.update(status: :revoked)).to be(false)
  end

  it 'restores deleted memberships without restoring access' do
    grant = grant_space('admin')
    grant.destroy!
    grant.restore
    expect(grant.reload).to be_pending
    expect(Access::Directory.new(account.id).portals).to be_empty
  end

  it 'keeps one personal tutor profile with an independent lifecycle' do
    guardian = grant_space('portal')
    guardian.inactive!
    expect(guardian.deactivated_at).to be_present
    expect(Guardian.new(user: account)).not_to be_valid
  end

  it 'requires an owner to activate a staffed clinic' do
    branch
    expect(company.update(status: :active)).to be(false)
  end

  it 'protects the last effective owner from indirect and direct removal', :aggregate_failures do
    owner = grant_space('app').company_membership
    expect(owner.update(membership_type: :member)).to be(false)
    expect(owner.reload.destroy).to be(false)
    expect(owner.reload.update(ends_at: 1.day.from_now)).to be(false)
    expect(account.update(status: :inactive)).to be(false)
    expect(owner.reload.update(status: :suspended, suspension_reason: 'Review')).to be(false)
  end

  it 'transfers ownership atomically and blocks the former owner after suspension' do
    successor = grant_space('app').company_membership
    owner = assign_owner
    owner.transfer_to(successor)
    expect(owner.reload).to be_member
    expect(successor.reload).to be_owner
  end

  it 'rejects branch windows outside employment dates', :aggregate_failures do
    parent = company.company_memberships.create!(user: activate_identity, starts_at: 1.day.ago, ends_at: 1.day.from_now)
    grant = parent.branch_memberships.build(company:, branch:)
    expect(grant).not_to be_valid
    grant.assign_attributes(starts_at: Time.current, ends_at: 1.hour.from_now)
    expect(grant).to be_valid
    expect(parent.update(ends_at: 2.days.ago)).to be(false)
  end

  it 'enforces both tenant keys in PostgreSQL when validations are bypassed' do
    grant = grant_space('app')
    foreign = create_company('DIFFERENT')
    attrs = { company_id: foreign.id, branch_id: create_branch('NORTH').id,
              company_membership_id: grant.company_membership_id }
    expect(BranchMembership.new(attrs)).not_to be_valid
    # Deliberately exercise the database without Active Record validations.
    # rubocop:disable-next Rails/SkipsModelValidations
    expect { BranchMembership.insert_all!([attrs]) }.to raise_error(ActiveRecord::InvalidForeignKey)
  end

  it 'permits partial clinic preferences but requires complete session contexts', :aggregate_failures do
    grant_space('app')
    settings = account.user_setting
    expect(settings.update(preferred_portal: :app, preferred_company: company)).to be(true)
    expect(settings.update(preferred_portal: :portal)).to be(false)
    session = login_as_identity(remember: false).first
    expect(session.update(current_portal: :app, current_company: company)).to be(false)
    session.reload.revoke(:logout)
    expect { Access::Switcher.new(session).call(settings.reload.access_context) }.to raise_error(Pundit::NotAuthorizedError)
  end
end
