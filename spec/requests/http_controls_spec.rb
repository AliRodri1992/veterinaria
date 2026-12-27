require 'rails_helper'

RSpec.describe 'HTTP controls', type: :request do
  it 'protects HTML responses without blocking the import map' do
    get '/up'

    expect(response.headers['X-Content-Type-Options']).to eq('nosniff')
    expect(response.headers['Content-Security-Policy']).to include("object-src 'none'", "base-uri 'self'")
  end

  it 'limits repeated requests from an IP and returns retry information' do
    app = Rack::Attack.new(->(_env) { [200, {}, []] })
    client = Rack::MockRequest.new(app)
    Timecop.freeze(Time.utc(2026, 1, 1)) do
      300.times { client.get('/visits', 'REMOTE_ADDR' => '192.0.2.5') }
      result = client.get('/visits', 'REMOTE_ADDR' => '192.0.2.5')

      expect(result.status).to eq(429)
      expect(result['retry-after']).to eq('60')
    end
  ensure
    Rack::Attack.reset!
  end
end
