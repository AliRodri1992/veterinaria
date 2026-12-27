require 'rails_helper'

RSpec.describe Audited::Audit do
  let(:record) { AuditSample.create!(name: 'Luna', password_digest: 'private') }
  let(:history) { described_class.where(auditable_type: 'AuditSample', auditable_id: record.id).ascending }

  before do
    # Both tables are local to this test connection and rolled back after each example.
    ApplicationRecord.connection.create_table(:audits, temporary: true) do |table|
      table.references :auditable, :associated, :user, polymorphic: true, index: false
      table.string :username, :action, :comment, :remote_address, :request_uuid
      table.jsonb :audited_changes
      table.integer :version, default: 0
      table.datetime :created_at
    end
    ApplicationRecord.connection.create_table(:audit_samples, temporary: true) do |table|
      table.string :name
      table.string :password_digest
      table.string :access_token
    end
    stub_const('AuditSample', Class.new(ApplicationRecord))
    AuditSample.audited
  end

  after do
    described_class.audited_class_names.delete('AuditSample')
  end

  it 'retains the ordered history and both values after deletion' do
    record.update!(name: 'Sol')
    record.destroy!

    expect(history.map(&:action)).to eq(%w[create update destroy])
    expect(history.second.audited_changes).to eq('name' => %w[Luna Sol])
  end

  it 'omits credentials and skips changes limited to secrets' do
    record.update!(password_digest: 'changed', access_token: 'private')
    record.destroy!

    expect(history.map(&:audited_changes)).to eq([{ 'name' => 'Luna' }, { 'name' => 'Luna' }])
  end

  it 'attributes a background change only within the actor block' do
    record
    described_class.as_user('import') { record.update!(name: 'Sol') }
    record.update!(name: 'Nube')

    expect(history.map(&:username)).to eq([nil, 'import', nil])
  end
end
