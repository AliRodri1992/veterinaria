require 'spec_helper'
require_relative '../../config/environment'

RSpec.describe RequestLimits do
  let(:client) { Rack::MockRequest.new(Rack::Attack.new(->(_env) { [200, {}, []] })) }
  let(:ip) { { 'REMOTE_ADDR' => '192.0.2.42' } }

  before { Timecop.freeze(Time.utc(2026, 1, 1, 0, 0, 7)) }
  after { Rack::Attack.reset! }

  {
    '/jobs' => [60, 60], '/login' => [10, 60], '/register' => [5, 3600],
    '/passwords' => [5, 900], '/otp' => [5, 600], '/rails/active_storage/direct_uploads' => [20, 60],
    '/reports/exports' => [5, 60]
  }.each do |path, (limit, period)|
    it "enforces the IP limit for #{path} and returns the remaining seconds" do
      limit.times { client.post(path, ip) }
      result = client.post("#{path}.json", ip)
      expect(result.status).to eq(429)
      expect(result['retry-after']).to eq((period - 7).to_s)
    end
  end

  it 'counts job subpaths together and isolates different clients' do
    60.times { client.get('/jobs/queues', ip) }
    expect(client.get('/jobs', ip).status).to eq(429)
    expect(client.get('/jobs', 'REMOTE_ADDR' => '192.0.2.43').status).to eq(200)
  end

  it 'resets the window and does not count form views as attempts' do
    10.times { client.post('/login', ip) }
    expect(client.get('/login', ip).status).to eq(200)
    Timecop.freeze(Time.utc(2026, 1, 1, 0, 1, 0))
    expect(client.post('/login', ip).status).to eq(200)
  end

  describe '.store' do
    before { allow(ENV).to receive(:fetch).and_call_original }

    it 'uses process memory only in local environments without Redis' do
      allow(ENV).to receive(:fetch).with('THROTTLE_TEST_REDIS_URL', nil).and_return(nil)
      expect(described_class.store).to be_a(ActiveSupport::Cache::MemoryStore)
    end

    it 'requires a shared store in production' do
      allow(Rails).to receive(:env).and_return(ActiveSupport::EnvironmentInquirer.new('production'))
      allow(ENV).to receive(:fetch).with('REDIS_URL', nil).and_return(nil)
      expect { described_class.store }.to raise_error(ArgumentError, /REDIS_URL/)
    end

    it 'builds a Redis store when configured' do
      allow(ENV).to receive(:fetch).with('THROTTLE_TEST_REDIS_URL', nil).and_return('redis://localhost:6379/15')
      expect(described_class.store).to be_a(ActiveSupport::Cache::RedisCacheStore)
    end
  end
end
