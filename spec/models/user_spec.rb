require 'rails_helper'
require_relative '../support/identity'
require_relative '../support/clinic'

RSpec.describe User do
  include_context 'with an identity'

  it 'creates a global identity, profile and defaults together', :aggregate_failures do
    expect(account.email).to eq('anna@example.org')
    expect(account.user_profile.full_name).to eq('Ana López')
    expect(account.user_setting).to be_theme_system
    expect(account).to be_pending
    expect { register_identity(' ANNA@EXAMPLE.ORG ') }.to raise_error(ActiveRecord::RecordInvalid)
  end

  it 'requires a profile, matching confirmation and verified activation', :aggregate_failures do
    expect(described_class.new(email: 'a@example.org', password: secret)).not_to be_valid
    expect(account.update(status: :active)).to be(false)
    expect(account.reload.update(status: :suspended)).to be(false)
    expect(account.reload.update(pending_email: account.email)).to be(false)
  end

  it 'normalizes names and calculates birthday boundaries', :aggregate_failures do
    profile = account.user_profile
    profile.update!(birth_date: Date.new(1999, 12, 31))
    expect(profile.initials).to eq('AL')
    expect(profile.preferred_name).to eq('Ana López')
    expect(profile.age(Date.new(2020, 12, 30))).to eq(20)
    expect(profile.age(Date.new(2020, 12, 31))).to eq(21)
    expect(profile.update(birth_date: Date.tomorrow)).to be(false)
    expect(profile.destroy).to be(false)
  end

  it 'rejects a renamed text file as an avatar' do
    profile = account.user_profile
    profile.avatar = { io: StringIO.new('plain text'), filename: 'photo.png', content_type: 'image/png' }
    expect(profile).not_to be_valid
  end

  it 'checks the bytes of existing stored attachments' do
    blob = ActiveStorage::Blob.create_and_upload!(io: StringIO.new('not an image'), filename: 'text.txt')
    profile = account.user_profile
    profile.avatar = blob
    expect(profile).not_to be_valid
  ensure
    blob&.delete
  end

  it 'hides children and reserves the email during logical deletion', :aggregate_failures do
    profile = account.user_profile
    account.destroy!
    expect(UserProfile.find_by(public_id: profile.public_id)).to be_nil
    expect(UserSetting.where(user_id: account.id)).to be_empty
    expect { register_identity }.to raise_error(ActiveRecord::RecordInvalid)
    account.restore
    expect(account.reload).to be_inactive
  end

  it 'validates weak, repeated and oversized passwords', :aggregate_failures do
    ['tiny', 'passwordpassword', '1234567890123456', '🐶' * 19].each do |candidate|
      expect(account.update(password: candidate, password_confirmation: candidate)).to be(false)
    end
    expect(account.update(password: secret, password_confirmation: 'bad')).to be(false)
  end

  it 'checks the configured offline compromised password file' do
    Tempfile.create do |file|
      file.puts Digest::SHA256.hexdigest(secret)
      file.flush
      allow(ENV).to receive(:fetch).and_call_original
      allow(ENV).to receive(:fetch).with('COMPROMISED_PASSWORDS_FILE', nil).and_return(file.path)
      expect(Authentication::PasswordPolicy.blocked?(secret)).to be(true)
    end
  end

  it 'keeps only five prior verifiers and rejects reuse', :aggregate_failures do
    six = (1..6).map { |index| "Another clinic password #{index}" }
    six.each { |candidate| account.replace_password(candidate, candidate) }
    expect(account.password_histories.count).to eq(5)
    expect(account.password_histories.first).to be_readonly
    expect { account.replace_password(six.first, six.first) }.to raise_error(ActiveRecord::RecordInvalid)
    expect { account.reload.replace_password(six.last, six.last) }.to raise_error(ActiveRecord::RecordInvalid)
  end

  context 'with clinic data' do
    include_context 'with a clinic'

    it 'keeps regional preferences separate from clinical settings', :aggregate_failures do
      settings = account.user_setting
      expect(settings.regional(:language_id, branch:)).to eq(country.language_id)
      expect(settings.regional(:time_zone_id, branch:)).to eq(branch.time_zone_id)
      settings.update!(time_format: 0)
      expect(settings.regional(:time_format, branch:)).to eq(0)
      expect { settings.regional(:currency_id) }.to raise_error(ArgumentError)
      expect(settings.update(records_per_page: 0)).to be(false)
    end

    it 'keeps personal channels private and global', :aggregate_failures do
      profile = account.user_profile
      phone = profile.phones.create!(country:, number: '612345678', is_primary: true)
      address = profile.addresses.create!(country:, street: 'Mayor', city_text: 'Burgos', is_primary: true,
                                          division_text: 'Burgos', postal_code_text: '09001')
      expect(profile.primary_phone).to eq(phone)
      expect(profile.primary_address).to eq(address)
      expect(phone.update(is_public: true)).to be(false)
      expect(profile.phones.build(country:, company:, number: '612345679')).not_to be_valid
      expect(address.dup).not_to be_valid
    end

    it 'enforces personal ownership and unique primaries outside Rails', :aggregate_failures do
      profile = account.user_profile
      phone = profile.phones.create!(country:, number: '612345678', is_primary: true)
      attrs = phone.attributes.except('id', 'public_id', 'owner_profile_id', 'owner_contact_id', 'owner_branch_id')
      expect { insert_phone(attrs.merge('number' => '+34612345679')) }.to raise_error(ActiveRecord::RecordNotUnique)
      expect { insert_phone(attrs.merge('company_id' => company.id)) }.to raise_error(ActiveRecord::StatementInvalid)
      expect { insert_phone(attrs.merge('phoneable_id' => -1)) }.to raise_error(ActiveRecord::InvalidForeignKey)
    end

    def insert_phone(attributes)
      Phone.transaction(requires_new: true) do
        Phone.insert!(attributes) # rubocop:disable Rails/SkipsModelValidations
      end
    end
  end
end
