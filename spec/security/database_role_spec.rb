require 'rails_helper'

RSpec.describe DatabaseRole do
  let(:connection) { ActiveRecord::Base.connection }

  it 'applies bounded statement, lock and abandoned transaction durations' do
    settings = connection.select_rows(<<~SQL.squish)
      SELECT current_setting('statement_timeout'), current_setting('lock_timeout'),
             current_setting('idle_in_transaction_session_timeout')
    SQL
    expect(settings.first).to eq(%w[15s 3s 1min])
  end

  it 'rejects the test database owner as an application login' do
    expect { described_class.verify!(connection) }.to raise_error(RuntimeError, /Unsafe PostgreSQL/)
  end

  it 'allows the restricted login inside a rolled-back test transaction' do
    connection.execute('CREATE ROLE vet_security_spec NOLOGIN')
    connection.execute('SET LOCAL ROLE vet_security_spec')
    expect { described_class.verify!(connection) }.not_to raise_error
  ensure
    connection.execute('RESET ROLE')
  end

  it 'treats quotes and SQL punctuation as literal catalog data' do
    name = "O'Brien; Clínica (100%)"
    language = Language.create!(code: 'zz', name: name, native_name: name)
    expect(Language.where(name: name).ids).to eq([language.id])
    expect(Language.where(name: "#{name}'").ids).to be_empty
  end
end
