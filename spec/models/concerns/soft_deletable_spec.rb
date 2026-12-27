require 'rails_helper'

RSpec.describe SoftDeletable do
  let(:record) { DeletionSample.create! }

  before do
    ApplicationRecord.connection.create_table(:deletion_samples, temporary: true) do |table|
      table.datetime :deleted_at
    end
    stub_const('DeletionSample', Class.new(ApplicationRecord))
    DeletionSample.include(described_class)
  end

  it 'hides destroyed rows while retaining the deletion timestamp' do
    record.destroy!

    expect(DeletionSample.exists?(record.id)).to be(false)
    expect(DeletionSample.only_deleted.find(record.id).deleted_at).to be_present
  end

  it 'restores the original row to normal queries' do
    record.destroy!
    DeletionSample.restore(record.id)

    expect(DeletionSample.find(record.id).deleted_at).to be_nil
  end

  it 'keeps records recoverable after a scoped bulk deletion' do
    other = DeletionSample.create!
    DeletionSample.where(id: record.id).delete_all

    expect(DeletionSample.only_deleted.ids).to eq([record.id])
    expect(DeletionSample.ids).to eq([other.id])
  end
end
