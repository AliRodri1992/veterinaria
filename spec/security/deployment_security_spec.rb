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
end
