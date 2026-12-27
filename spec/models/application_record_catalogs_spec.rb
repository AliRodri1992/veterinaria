require 'rails_helper'
require_relative '../../db/seed_progress'

RSpec.describe ApplicationRecord do
  let(:models) do
    [Language, TranslationNamespace, Translation, Currency, TimeZone, MeasurementCategory, UnitOfMeasure,
     Country, AdministrativeDivision, City, PostalCode, SettlementType, Settlement]
  end
  let(:spain) { Country.find_by!(code: 'ES') }
  let(:province) { spain.administrative_divisions.find_by!(code: 'BU') }

  before do
    allow(SeedProgress).to receive(:log)
    load Rails.root.join('db/seeds.rb')
  end

  it 'seeds all thirteen catalogs repeatedly without changing row identities' do
    ids = models.map { |model| model.order(:id).ids }
    expect(ids).to all(be_present)
    expect { load Rails.root.join('db/seeds.rb') }.not_to(change { models.map { |model| model.order(:id).ids } })
  end

  it 'requires valid data and rejects duplicate natural keys on every model' do
    expect(models.map(&:new)).to all(be_invalid)
    expect(models.map { |model| model.first!.dup }).to all(be_invalid)
  end

  it 'backs model uniqueness with database indexes' do
    models.each do |model|
      expect(model.connection.indexes(model.table_name).select(&:unique)).not_to be_empty
    end
  end

  it 'preserves the Spanish postal hierarchy and leading zeros' do
    area = spain.postal_codes.find_by!(code: '09692').settlements.find_by!(name: 'San Roque')
    expect(area.city.administrative_division).to eq(province)
    expect(area.settlement_type.code).to eq('neighborhood')
  end

  it 'keeps language and namespace identities independent' do
    namespace = TranslationNamespace.find_by!(code: 'units')
    entries = namespace.translations.where(key: 'kg')
    expect(entries.find_by!(language: Language.find_by!(code: 'en')).value).to eq('Kilogram')
    expect(entries.find_by!(language: Language.find_by!(code: 'es')).value).to eq('Kilogramo')
  end

  it 'accepts the same key in a different namespace' do
    other = TranslationNamespace.create!(code: 'labels', name: 'Etiquetas')
    expect(other.translations.build(key: 'kg', value: 'kg', language: spain.language)).to be_valid
  end

  it 'rejects invalid identifiers and precision' do
    expect(TimeZone.new(identifier: 'Invalid/Zone')).to be_invalid
    expect(Currency.new(code: 'GBP', name: 'Pound', symbol: '£', decimal_places: -1)).to be_invalid
  end

  it 'converts scales and offsets without floating point arithmetic' do
    mass = MeasurementCategory.find_by!(code: 'mass')
    expect(mass.units_of_measure.find_by!(code: 'g').to_base(1250)).to eq(BigDecimal('1.25'))
    expect(UnitOfMeasure.find_by!(code: 'k').to_base('273.15')).to eq(0)
  end

  it 'rejects nonpositive conversion factors' do
    unit = UnitOfMeasure.find_by!(code: 'kg')
    expect(unit.update(factor: 0)).to be(false)
  end

  it 'rejects circular and cross-country divisions' do
    child = province.children.create!(code: 'BU-1', name: 'Distrito', kind: 'district', country: spain)
    expect(province.update(parent: child)).to be(false)
    expect(child.update(country: Country.find_by!(code: 'CA'))).to be(false)
  end

  it 'prevents links to postal codes of another country' do
    foreign_code = Country.find_by!(code: 'CA').postal_codes.create!(code: 'k1a 0b1')
    expect(foreign_code.code).to eq('K1A 0B1')
    expect(province.cities.first!.settlements.first!.update(postal_code: foreign_code)).to be(false)
  end

  it 'validates the postal pattern and handles countries without rules' do
    expect(spain.postal_codes.build(code: 'ABC')).to be_invalid
    expect(PostalCode.new(country: Country.new(code: 'ZZ'), code: '12345')).to be_invalid
  end

  it 'prevents moving existing postal codes and divisions between countries' do
    target = Country.find_by!(code: 'US')
    expect(spain.postal_codes.first!.update(country: target)).to be(false)
    expect(province.update(country: target)).to be(false)
  end

  it 'protects the country identifier and the city hierarchy' do
    other = spain.administrative_divisions.create!(code: 'M', kind: 'province', name: 'Madrid')
    expect(province.cities.first!.update(administrative_division: other)).to be(false)
    expect(spain.update(code: 'FR')).to be(false)
  end

  it 'allows multiple settlements for one postal code' do
    area = spain.postal_codes.first!.settlements.first!.dup
    area.name = 'Otro barrio'
    expect(area).to be_valid
  end

  it 'keeps referenced countries in place' do
    expect(spain.destroy).to be(false)
  end
end
