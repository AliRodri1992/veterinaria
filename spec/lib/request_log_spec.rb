require 'spec_helper'
require_relative '../../lib/request_log'

RSpec.describe RequestLog do
  let(:data) { { method: 'GET', controller: 'VisitsController', action: 'index', status: 200, duration: 3.2 } }

  it 'correlates requests with UTC timestamps and preserves timing data' do
    request = Struct.new(:request_id).new('req-123')
    fields = described_class.call(data, { request: request })

    expect(fields).to include(data.merge(request_id: 'req-123'))
    expect(fields[:timestamp]).to match(/\.\d{3}Z\z/)
  end

  it 'keeps only the exception class and excludes sensitive values' do
    unsafe = { path: '/reset/secret', location: '/secret', params: { token: 'secret' }, error: 'secret' }
    fields = described_class.call(data.merge(unsafe), { exception: %w[RuntimeError secret] })

    expect(fields.except(:timestamp)).to eq(data.merge(error_class: 'RuntimeError'))
  end

  it 'handles events without an HTTP request' do
    fields = described_class.call({ action: 'subscribe', params: 'private' }, {})

    expect(fields.except(:timestamp)).to eq(action: 'subscribe')
  end
end
