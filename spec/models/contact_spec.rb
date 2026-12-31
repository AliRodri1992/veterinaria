require 'rails_helper'
require_relative '../support/clinic'

RSpec.describe Contact do
  include_context 'with a clinic'
  before { assign_owner }

  let(:contact) { branch.contacts.build(company:, first_name: 'Ana', last_name: 'Gil') }

  it 'requires a channel and normalizes the only email', :aggregate_failures do
    expect(contact).not_to be_valid
    contact.update!(email: ' ANA@example.com ')
    expect([contact.full_name, contact.email]).to eq(['Ana Gil', 'ana@example.com'])
  end

  it 'normalizes phones, protects privacy and prevents duplicates', :aggregate_failures do
    contact.phones.build(company:, country:, number: '612 345 678')
    contact.save!
    phone = contact.phones.first
    expect(phone.number).to eq('+34612345678')
    expect(phone.dup).not_to be_valid
    expect(phone.destroy).to be(false)
    expect(phone.update(status: :inactive)).to be(false)
    phone.reload
    expect(phone.update(is_public: true)).to be(false)
    expect(phone.update(is_public: false, number: '123')).to be(false)
  end

  it 'checks the owner type before resolving the class' do
    contact.contactable_type = 'UnknownOwner'
    expect(contact).not_to be_valid
  end

  it 'rejects another tenant as owner' do
    expect(company.contacts.build(company: create_company('OTHER'), first_name: 'A', last_name: 'B',
                                  email: 'a@example.org')).not_to be_valid
  end

  it 'enforces tenant ownership even outside the model' do
    phone = branch.phones.create!(company:, country:, number: '612345678')
    other = create_company('OTHER')
    expect do
      Phone.transaction(requires_new: true) do
        Phone.where(id: phone.id).update_all(company_id: other.id) # rubocop:disable Rails/SkipsModelValidations
      end
    end.to raise_error(ActiveRecord::InvalidForeignKey)
  end

  it 'checks free text, coordinates and catalog hierarchy', :aggregate_failures do
    address = add_address
    expect(address.formatted_lines.join).to include('09001')
    expect(address.update(latitude: 91, postal_code_text: 'bad')).to be(false)
    area = Settlement.first
    expect(address.reload.update(settlement: area, city: area.city)).to be(false)
    address.update!(city_text: nil, postal_code_text: nil, division_text: nil,
                    administrative_division: area.city.administrative_division, postal_code: area.postal_code)
    expect(address.formatted_lines.join).to include(area.name)
  end

  it 'requires a public emergency line before publication', :aggregate_failures do
    branch
    company.active!
    expect(branch.update(is_public: true, provides_emergency_service: true, emergency_24_hours: true)).to be(false)
    add_address
    branch.phones.create!(company:, country:, number: '612345678', phone_type: :emergency, is_public: true)
    expect(branch.save).to be(true)
  end

  it 'protects published addresses and emergency channels', :aggregate_failures do
    address = add_address
    company.active!
    phone = branch.phones.create!(company:, country:, number: '612345678', phone_type: :emergency, is_public: true)
    branch.update!(is_public: true, provides_emergency_service: true)
    expect(address.destroy).to be(false)
    phone.update!(label: 'Urgent')
    expect(phone.destroy).to be(false)
    expect(phone.update(is_public: false)).to be(false)
    branch.update!(is_public: false)
    expect([phone.reload.destroy, address.reload.destroy]).to all(be_truthy)
  end

  it 'allows only one primary per applicable scope', :aggregate_failures do
    contact.update!(email: 'a@example.com', is_primary: true)
    address = add_address
    address.update!(is_primary: true)
    phone = branch.phones.create!(country:, company:, number: '612345678', is_primary: true)
    expect(contact.dup).not_to be_valid
    expect(address.dup).not_to be_valid
    expect(phone.dup.update(number: '612345679')).to be(false)
  end

  it 'allows a branch to hide an inherited network', :aggregate_failures do
    network = SocialNetwork.find_by!(code: 'facebook')
    attrs = { company:, social_network: network, url: 'https://facebook.com/clinic' }
    profile = company.social_profiles.create!(**attrs, is_public: true)
    expect(branch.public_social_profiles).to contain_exactly(profile)
    local = branch.social_profiles.create!(**attrs)
    expect(branch.public_social_profiles).to be_empty
    network.inactive!
    expect(local.reload).not_to be_valid
  end

  it 'only accepts approved network hosts and supports restoring a profile', :aggregate_failures do
    network = SocialNetwork.find_by!(code: 'facebook')
    profile = company.social_profiles.create!(company:, social_network: network, url: 'https://www.facebook.com/clinic')
    profile.destroy!
    profile.restore
    expect(profile.reload).not_to be_deleted
    expect(profile.update(url: 'https://facebook.com.example.org')).to be(false)
    expect(profile.update(url: 'bad url')).to be(false)
    expect(profile.update(url: 'javascript:invalid')).to be(false)
  end
end
