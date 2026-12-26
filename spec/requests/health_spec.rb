require 'rails_helper'

RSpec.describe 'Application health', type: :request do
  it 'serves the endpoint used by Docker' do
    get rails_health_check_path
    expect(response).to have_http_status(:ok)
  end
end
