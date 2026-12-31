require 'rails_helper'
require_relative '../support/clinic'

RSpec.describe Company do
  include_context 'with a clinic'
  before { assign_owner }

  it 'requires an operating branch before activation and records transitions', :aggregate_failures do
    expect(company.update(status: :active)).to be(false)
    branch
    company.save!
    expect(company.activated_at).to be_present
    company.suspended!
    expect(company.suspended_at).to be_present
    expect(company).not_to be_valid(:billing)
  end

  it 'reserves the code and rejects duplicate fiscal identifiers' do
    company.update!(tax_identifier: 'abc')
    other = create_company('SECOND')
    expect(other.update(tax_identifier: ' ABC ')).to be(false)
  end

  it 'keeps a single active headquarters and protects the last operating location', :aggregate_failures do
    branch.make_headquarters
    company.active!
    expect(branch.destroy).to be(false)
    expect(branch.update(status: :inactive)).to be(false)
    create_branch('NEXT').make_headquarters
    expect(branch.reload).not_to be_is_headquarters
  end

  it 'resolves email and logo defaults' do
    expect([branch.effective_email, branch.effective_logo]).to eq([company.email, company.logo])
  end

  it 'preserves explicit false and zero values and inherits omitted settings', :aggregate_failures do
    branch.create_branch_setting!(company:, enable_email_notifications: false, booking_advance_days: 0)
    expect(branch.settings.fetch(:enable_email_notifications)).to be(false)
    expect(branch.settings.fetch(:booking_advance_days)).to eq(0)
    expect(branch.settings.fetch(:appointment_interval)).to eq(15)
  end

  it 'checks both sides of an inherited separator change', :aggregate_failures do
    override = branch.create_branch_setting!(company:, decimal_separator: '.')
    defaults = company.company_setting
    expect(defaults.update(decimal_separator: ',', thousands_separator: '.')).to be(false)
    expect(defaults.errors[:base]).to be_present
    expect(defaults.reload.update(decimal_separator: ',')).to be(false)
    defaults.reload
    expect(override.update(decimal_separator: ',')).to be(false)
    expect(override.update(weight_unit: company.company_setting.length_unit)).to be(false)
    expect(override.destroy).to be(false)
  end

  it 'rejects cross-company settings' do
    expect(branch.build_branch_setting(company: create_company('OTHER'))).not_to be_valid
  end
end
