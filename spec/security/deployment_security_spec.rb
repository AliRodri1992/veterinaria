require 'spec_helper'
require_relative '../../config/environment'
require_relative '../../lib/deployment_security'

RSpec.describe DeploymentSecurity do
  it 'accepts only explicit hostnames' do
    expect(described_class.hosts('app.example.org, portal.example.org')).to eq(%w[app.example.org portal.example.org])
  end

  ['', ' ', '.example.org', '*.example.org', 'https://app.example.org', 'ok.example,'].each do |value|
    it "rejects an invalid host configuration #{value.inspect}" do
      expect { described_class.hosts(value) }.to raise_error(ArgumentError)
    end
  end

  it 'uses the first trusted host for HTTPS mail links and protects session cookies', :aggregate_failures do
    config = Rails::Application::Configuration.new(Rails.root)
    config.action_mailer = ActiveSupport::OrderedOptions.new
    described_class.apply(config, 'app.example.org, portal.example.org')

    expect(config.force_ssl).to be(true)
    expect(config.ssl_options).to eq(hsts: { expires: 1.year, subdomains: false })
    expect(config.session_options).to include(secure: true, httponly: true, same_site: :lax)
    expect(config.action_mailer.default_url_options).to eq(host: 'app.example.org', protocol: 'https')
  end
end
