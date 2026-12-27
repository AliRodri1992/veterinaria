require 'rails_helper'

RSpec.describe BranchPolicy do
  let(:access) { BranchAccess.new(user_id: 1, company_id: 2, branch_id: 3, role: :reader) }

  before do
    stub_const('ScopedVisit', Class.new(ApplicationRecord) { self.table_name = 'scoped_visits' })
    stub_const('ScopedVisitPolicy', Class.new(described_class) do
      def self.permissions = { reader: %i[index show] }
    end)
    ScopedVisit.connection.create_table(:scoped_visits, temporary: true) do |table|
      table.bigint :company_id, :branch_id, null: false
    end
    ScopedVisit.create!([{ company_id: 2, branch_id: 3 }, { company_id: 2, branch_id: 4 },
                         { company_id: 5, branch_id: 3 }, { company_id: 2, branch_id: 3 }])
  end

  it 'limits both model queries and filtered relations to the selected membership' do
    expect(Pundit.policy_scope!(access, ScopedVisit).order(:id).ids).to eq([1, 4])
    expect(Pundit.policy_scope!(access, ScopedVisit.where(id: 2..4)).ids).to eq([4])
  end

  it 'hides a known foreign identifier and rejects unauthorized roles' do
    expect { Pundit.policy_scope!(access, ScopedVisit).find(3) }.to raise_error(ActiveRecord::RecordNotFound)
    expect(Pundit.policy_scope!(access.with(role: :unknown), ScopedVisit)).to be_empty
  end
end
