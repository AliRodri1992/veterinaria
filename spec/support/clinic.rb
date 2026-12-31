require_relative '../../db/seed_progress'

RSpec.shared_context 'with a clinic' do
  before do
    allow(SeedProgress).to receive(:log)
    load Rails.root.join('db/seeds.rb')
  end

  let(:country) { Country.find_by!(code: 'ES') }
  let(:company) { create_company('ACME') }
  let(:branch) { create_branch('HQ') }

  def assign_owner
    password = 'A temporary owner phrase!'
    user = User.create!(email: 'owner@example.org', password:, password_confirmation: password,
                        user_profile: UserProfile.new(first_name: 'Owner', last_name: 'Test'),
                        status: :active, email_verified_at: Time.current)
    company.company_memberships.create!(user:, membership_type: :owner, status: :active)
  end

  def create_company(code)
    Company.create!(country:, code:, name: code, email: 'clinic@example.com')
  end

  def create_branch(code)
    company.branches.create!(country:, name: code, code:, time_zone: TimeZone.find_by!(identifier: 'Europe/Madrid'),
                             status: :active)
  end

  def add_address
    branch.addresses.create!(company:, country:, street: 'Mayor', city_text: 'Burgos',
                             division_text: 'Burgos', postal_code_text: '09001')
  end
end
