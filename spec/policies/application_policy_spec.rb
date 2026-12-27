require 'rails_helper'

RSpec.describe ApplicationPolicy, type: :policy do
  subject(:policy) { described_class.new(nil, Object.new) }

  it 'denies every action until a policy explicitly grants access' do
    expect(policy).to forbid_all_actions
  end

  it 'requires an explicit scope instead of exposing every record' do
    scope = described_class::Scope.new(nil, [])
    expect { scope.resolve }.to raise_error(NoMethodError, /define #resolve/)
  end
end
