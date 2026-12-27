require 'rails_helper'

RSpec.describe AddressFormat do
  it 'declares the Mexican fields without loading addresses' do
    expect(described_class.new('MX').required_fields).to include(:municipality, :settlement, :postal_code)
  end

  it 'keeps optional fields off Spanish address lines' do
    lines = described_class.new('ES').lines_for(street: 'Calle Mayor 1', city: 'Madrid',
                                                administrative_division: 'Madrid', postal_code: '28001')
    expect(lines).to eq(['Calle Mayor 1', '28001 Madrid', 'Madrid'])
  end

  it 'normalizes Canadian codes and accepts string keys' do
    lines = described_class.new('ca').lines_for('street' => '1 Main St', 'city' => 'Ottawa',
                                                'administrative_division' => 'ON', 'postal_code' => ' k1a 0b1 ')
    expect(lines.last).to eq('Ottawa ON K1A 0B1')
  end

  it 'recognizes ZIP and ZIP+4 but rejects invalid lengths' do
    format = described_class.new('US')
    expect(%w[02108 02108-1234].all? { |code| format.valid_postal_code?(code) }).to be(true)
    expect(format.valid_postal_code?('123')).to be(false)
  end

  it 'puts the Brazilian postal code on a separate line' do
    fields = { street: 'Rua A 1', settlement: 'Centro', city: 'São Paulo', administrative_division: 'SP' }
    format = described_class.new('BR')
    expect(format.lines_for(fields.merge(postal_code: '01001-000')).last).to eq('01001-000')
    expect { format.lines_for(fields.merge(postal_code: 'invalid')) }.to raise_error(ArgumentError)
  end

  it 'rejects incomplete addresses and unsupported formats' do
    expect { described_class.new('US').lines_for(street: ' ') }.to raise_error(ArgumentError, /street/)
    expect { described_class.new('ZZ') }.to raise_error(KeyError)
  end
end
