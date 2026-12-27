require 'spec_helper'
require_relative '../../../config/environment'

RSpec.describe ActionDispatch::ContentSecurityPolicy do
  def page_response
    Rack::MockRequest.new(Rails.application).get('/', 'HTTP_HOST' => 'www.example.com')
  end

  it 'uses a fresh nonce on every page' do
    policies = Array.new(2) { page_response['content-security-policy'] }
    expect(policies.uniq.size).to eq(2)
    expect(policies.first).to include("default-src 'self'", "form-action 'self'", "script-src 'self' 'nonce-")
  end

  it 'authorizes both inline import map scripts with the header nonce' do
    result = page_response
    nonce = result['content-security-policy'][/'nonce-([^']+)'/, 1]
    scripts = Nokogiri::HTML(result.body).css('script[type="importmap"], script[type="module"]')
    expect(scripts.pluck('nonce')).to eq([nonce, nonce])
    expect(result['content-security-policy']).not_to include('unsafe-inline', 'unsafe-eval')
  end
end
