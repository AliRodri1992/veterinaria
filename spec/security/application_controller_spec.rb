require 'spec_helper'
require_relative '../../config/environment'

RSpec.describe ApplicationController do
  let(:access) { BranchAccess.new(user_id: 3, company_id: 1, branch_id: 2, role: :reader) }
  let(:controller) do
    Class.new(described_class) do
      def show
        head :ok
      end

      def index
        authorize Country
        head :ok
      end

      def destroy
        authorize Country
        head :ok
      end
    end
  end

  before do
    stub_const('ProtectedController', controller)
    stub_const('CountryPolicy', Class.new(ApplicationPolicy) { def index? = true })
  end

  def request_action(action)
    controller.action(action).call(Rack::MockRequest.env_for('/?company_id=1&branch_id=2&role=admin')).first
  end

  it 'rejects requests without a trusted membership before the action runs' do
    expect(request_action(:show)).to eq(401)
  end

  it 'detects a missing authorization check' do
    Current.set(access: access) do
      expect { request_action(:show) }.to raise_error(Pundit::AuthorizationNotPerformedError)
    end
  end

  it 'requires a scope even for permitted lists' do
    Current.set(access: access) do
      expect { request_action(:index) }.to raise_error(Pundit::PolicyScopingNotPerformedError)
    end
  end

  it 'rejects an unauthorized operation' do
    Current.set(access: access) { expect(request_action(:destroy)).to eq(403) }
  end
end
