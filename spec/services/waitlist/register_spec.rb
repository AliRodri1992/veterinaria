require 'rails_helper'

RSpec.describe Waitlist::Register do
  it 'absorbs a database race without scheduling a second notification' do
    entry = instance_double(WaitlistEntry)
    allow(entry).to receive(:save).and_raise(ActiveRecord::RecordNotUnique)
    expect(described_class.persist(entry) { raise 'Unexpected delivery' }).to be(true)
  end
end
