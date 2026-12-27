require 'spec_helper'
require_relative '../../config/environment'

RSpec.describe BranchPolicy do
  let(:access) { BranchAccess.new(user_id: 7, company_id: 1, branch_id: 4, role: :reader) }
  let(:record) { Struct.new(:company_id, :branch_id).new(1, 4) }
  let(:policy) do
    Class.new(described_class) do
      def self.permissions
        { reader: %i[index show], manager: %i[create update destroy export download restore] }
      end
    end
  end

  it 'rejects incomplete memberships' do
    expect { access.with(branch_id: nil) }.to raise_error(ArgumentError)
  end

  it 'requires explicit permissions even inside the same branch' do
    expect(described_class.new(access, record).show?).to be(false)
    expect(policy.new(access, record).show?).to be(true)
  end

  it 'rejects anonymous and unknown roles' do
    expect(policy.new(nil, record).index?).to be(false)
    expect(policy.new(access.with(role: :unknown), record).index?).to be(false)
  end

  shared_examples 'an isolated operation' do |operation, role|
    it "checks company and branch for #{operation}", :aggregate_failures do
      membership = access.with(role: role)
      expect(policy.new(membership, record).public_send(operation)).to be(true)
      expect(policy.new(membership.with(company_id: 2), record).public_send(operation)).to be(false)
      expect(policy.new(membership.with(branch_id: 9), record).public_send(operation)).to be(false)
    end
  end

  it_behaves_like 'an isolated operation', :show?, :reader

  %i[create? edit? update? destroy? export? download? restore?].each do |operation|
    it_behaves_like 'an isolated operation', operation, :manager

    it "denies #{operation} to a reader" do
      expect(policy.new(access, record).public_send(operation)).to be(false)
    end
  end

  it 'does not allow a membership to expand a query to multiple branches' do
    expect { access.with(branch_id: [4, 9]) }.to raise_error(ArgumentError)
    expect { access.with(role: 'reader') }.to raise_error(ArgumentError)
  end
end
