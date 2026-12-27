require_relative '../../db/seed_progress'

RSpec.shared_context 'with a clinic' do
  before do
    allow(SeedProgress).to receive(:log)
    load Rails.root.join('db/seeds.rb')
  end

  let(:country) { Country.find_by!(code: 'ES') }
  let(:company) { create_company('ACME') }
  let(:branch) { create_branch('HQ') }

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
