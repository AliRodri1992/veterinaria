require 'rails_helper'

RSpec.describe 'PawCare layouts', type: :request do
  {
    '/' => 'Tu veterinaria', '/pricing' => 'Planes', '/login' => 'Iniciar sesión',
    '/register' => 'Registrar', '/portal/dashboard' => 'Portal de tutores',
    '/app/dashboard' => 'Panel veterinario', '/admin/dashboard' => 'Administración SaaS'
  }.each do |path, heading|
    it "renders #{path} inside the shared shell" do
      get path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include(heading, 'data-controller="theme"')
    end
  end

  it 'cannot switch workspace with a query string' do
    get portal_dashboard_path, params: { area: 'admin' }
    expect(response.body).to include('Mis mascotas')
    expect(response.body).not_to include('Suscripciones')
  end
end
