require 'rails_helper'

RSpec.describe Waitlist::Campaign do
  it 'requires a versioned HTTPS notice for an enabled production campaign' do
    allow(Rails).to receive(:env).and_return(ActiveSupport::EnvironmentInquirer.new('production'))
    allow(ENV).to receive(:fetch).and_call_original
    allow(ENV).to receive(:fetch).with('WAITLIST_ENABLED', 'false').and_return('true')
    allow(described_class).to receive(:notice).and_return('https://example.org/notice')
    allow(described_class).to receive(:version).and_return('', '2026-12')
    expect(described_class.open?).to be(false)
    expect(described_class.open?).to be(true)
  end
end
