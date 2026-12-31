require 'rails_helper'
require_relative '../../db/development_super_admin'

RSpec.describe DevelopmentSuperAdmin, type: :request do
  let(:password) { SecureRandom.urlsafe_base64(32) }
  let(:email) { described_class::EMAIL }

  before do
    Authorization::Templates.install
    allow(ENV).to receive(:fetch).and_call_original
    allow(ENV).to receive(:fetch).with(described_class::KEY).and_return(password)
  end

  it 'fails closed outside development even if a password is set' do
    expect { described_class.install }.to raise_error(RuntimeError, /Solo se permite/)
    expect(User.identified_by(email)).not_to exist
  end

  context 'with a development database' do
    before { allow(described_class).to receive(:ensure_development!) }

    it 'seeds a verified administrator once and signs into the SaaS dashboard', :aggregate_failures do
      expect(described_class.install).to eq(:created)
      expect(described_class.install).to eq(:existing)
      expect(PlatformMembershipRole.count).to eq(1)
      expect(User.identified_by(email).sole).to be_super_admin
      post login_path, params: { email:, password: }
      expect(response).to redirect_to(admin_dashboard_path)
      follow_redirect!
      expect(response).to have_http_status(:ok)
      delete logout_path
      expect(Session.live).to be_empty
    end

    it 'never promotes a pre-existing account with the reserved email' do
      profile = UserProfile.new(first_name: 'Test', last_name: 'User')
      user = User.create!(email:, password:, password_confirmation: password, user_profile: profile,
                          status: :active, email_verified_at: Time.current)
      expect { described_class.install }.to raise_error(RuntimeError, /ya existe/)
      expect(user.reload).not_to be_super_admin
    end

    it 'rejects inconsistent credentials without replacing the password' do
      described_class.install
      allow(ENV).to receive(:fetch).with(described_class::KEY).and_return(SecureRandom.hex(20))
      expect { described_class.install }.to raise_error(RuntimeError, /ya existe/)
      expect(User.identified_by(email).sole).to be_valid_password(password)
    end
  end
end
