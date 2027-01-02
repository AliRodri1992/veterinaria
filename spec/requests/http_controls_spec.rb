require 'rails_helper'

RSpec.describe 'HTTP controls', type: :request do
  it 'protects HTML responses without blocking the import map' do
    get '/up'

    expect(response.headers['X-Content-Type-Options']).to eq('nosniff')
    expect(response.headers['Content-Security-Policy']).to include("object-src 'none'", "base-uri 'self'")
  end

  it 'offers HTML clients a localized retry page without changing the JSON contract', :aggregate_failures do
    Rack::Attack.reset!
    6.times { post register_path, headers: { 'ACCEPT' => 'text/html' } }
    expect(response).to have_http_status(:too_many_requests)
    expect(response.media_type).to eq('text/html')
    expect(response.body).to include('Demasiadas solicitudes', response.headers.fetch('Retry-After'))
    expect(response.body).to include('Volver a iniciar sesión')
    post register_path, headers: { 'ACCEPT' => 'application/json' }
    expect(response.parsed_body).to eq('error' => 'too_many_requests')
  ensure
    Rack::Attack.reset!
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
