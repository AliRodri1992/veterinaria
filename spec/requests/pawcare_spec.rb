require 'rails_helper'
require_relative '../support/workspaces'

RSpec.describe 'PawCare layouts', type: :request do
  include_context 'with workspace grants'

  {
    '/' => 'Tu veterinaria', '/login' => 'Iniciar sesión',
    '/register' => 'Registrar', '/portal/dashboard' => 'Portal de tutores',
    '/app/dashboard' => 'Panel veterinario', '/admin/dashboard' => 'Administración SaaS'
  }.each do |path, heading|
    it "renders #{path} inside the shared shell" do
      if path.end_with?('/dashboard')
        grant_space(path.split('/').second)
        sign_in_account
      end
      get path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include(heading, 'data-controller="theme"')
    end
  end

  it 'redirects legacy pricing links to the plan comparison' do
    get pricing_path
    expect(response).to redirect_to(root_url(anchor: 'planes'))
  end

  it 'cannot switch workspace with a query string' do
    grant_space('portal')
    sign_in_account
    get portal_dashboard_path, params: { area: 'admin' }
    expect(response.body).to include('Mis mascotas')
    expect(response.body).not_to include('Suscripciones')
  end
end
