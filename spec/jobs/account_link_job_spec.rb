require 'rails_helper'
require_relative '../support/identity'

RSpec.describe AccountLinkJob, type: :job do
  include ActiveJob::TestHelper

  include_context 'with an identity'

  let(:arguments) { [account.id, :verification, account.verification_version] }

  it 'inherits the application adapter and queues only an id, purpose and version' do
    expect(described_class.queue_adapter).to equal(ApplicationJob.queue_adapter)
    expect { described_class.enqueue(account, :verification) }
      .to have_enqueued_job(described_class).on_queue('identity')
      .with(account.id, :verification, account.verification_version + 1)
  end

  it 'does not publish a link for a rolled back account change' do
    expect do
      User.transaction do
        described_class.enqueue(account, :verification)
        raise ActiveRecord::Rollback
      end
    end.not_to have_enqueued_job(described_class)
  end

  it 'schedules a bounded retry on a failed SMTP connection' do
    allow(AccountMailer).to receive(:link).and_raise(Net::OpenTimeout)
    expect do
      described_class.perform_now(*arguments)
      2.times { ActiveJob::Base.execute(enqueued_jobs.shift) }
    end.to raise_error(Net::OpenTimeout)
    expect(AccountMailer).to have_received(:link).exactly(3).times
  end

  it 'does not automatically retry an ambiguous read timeout' do
    allow(AccountMailer).to receive(:link).and_raise(Net::ReadTimeout)
    expect { described_class.perform_now(*arguments) }.to raise_error(Net::ReadTimeout)
    expect(enqueued_jobs).to be_empty
  end
end
