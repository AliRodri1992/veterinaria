require 'rails_helper'

RSpec.describe 'Mission Control Jobs', type: :request do
  it 'keeps the dashboard and engine out of the test environment' do
    https!
    get '/jobs'

    expect(response).to have_http_status(:not_found)
    expect(defined?(MissionControl::Jobs)).to be_nil
  end
end
