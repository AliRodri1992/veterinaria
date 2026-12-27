require 'rails_helper'
require 'roo-xls'
require 'caxlsx'

RSpec.describe Veterinaria::Application do
  it 'uses Mexican currency and telephone numbers by default' do
    expect(Money.new(100).currency.iso_code).to eq('MXN')
    expect(Phonelib.parse('5512345678').e164).to eq('+525512345678')
  end

  it 'validates the structure of addresses without a DNS request' do
    expect(ValidEmail2::Address.new('doctor@example.org')).to be_valid
    expect(ValidEmail2::Address.new('invalid')).not_to be_valid
  end

  it 'keeps both chart engines and nested form helpers available' do
    helpers = ActionController::Base.helpers
    expect(helpers).to respond_to(:apex_line_chart, :line_chart, :link_to_add_association)
    expect(helpers.method(:line_chart).owner.name).to start_with('Chartkick')
  end

  it 'reads both Excel formats and preserves text in exported workbooks' do
    package = Axlsx::Package.new
    package.workbook.add_worksheet { |sheet| sheet.add_row ['Clínica'] }
    book = Roo::Excelx.new(package.to_stream)

    expect(book.cell(1, 1)).to eq('Clínica')
    expect(Roo::CLASS_FOR_EXTENSION[:xls]).to eq(Roo::Excel)
  ensure
    book&.close
  end

  it 'sets HTTP timeouts without making external calls' do
    expect(Faraday.new.options.open_timeout).to eq(3)
    expect(Faraday.new.options.timeout).to eq(10)
  end

  it 'disables local files and JavaScript in PDF rendering' do
    expect(WickedPdf.config).to include(disable_local_file_access: true, disable_javascript: true)
    expect(MiniMagick.timeout).to eq(15)
  end
end
