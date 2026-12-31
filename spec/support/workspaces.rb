require_relative 'clinic'
require_relative 'identity'

RSpec.shared_context 'with workspace grants' do
  include_context 'with a clinic'
  include_context 'with an identity'

  before { Rack::Attack.reset! }

  def grant_space(area)
    user = activate_identity
    case area
    when 'app'
      grant_clinic(user)
    when 'portal'
      Guardian.create!(user:, status: :active)
    when 'admin'
      PlatformMembership.create!(user:, status: :active)
    end
  end

  def grant_clinic(user)
    parent = CompanyMembership.create!(company:, user:, membership_type: :owner, status: :active)
    branch.update!(name: 'Clínica Centro')
    company.active!
    parent.branch_memberships.create!(branch:, company:, status: :active)
  end

  def enter_dashboard(path)
    grant_space(path.split('/').second)
    visit login_path
    fill_in 'Correo electrónico', with: account.email
    fill_in 'Contraseña', with: secret
    click_button 'Iniciar sesión'
    page.assert_current_path(path)
  end

  def sign_in_account
    post login_path, params: { email: account.email, password: secret }
  end
end
