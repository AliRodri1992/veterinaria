require 'rails_helper'
require_relative '../../db/seed_progress'

RSpec.describe SeedProgress do
  it 'reports the environment, ordered catalogs, elapsed time and completion on stdout' do
    progress = %r{\[semillas\]\[test\].*\[1/2\] locales.rb.*Cargando idiomas.*\d+ ms.*\[2/2\].*Carga completada}m
    expect { described_class.run(%w[locales money_and_time]) }.to output(progress).to_stdout
  end

  it 'identifies the failed catalog and propagates the exception without printing its message' do
    allow(Language).to receive(:create_with).and_raise(ArgumentError, 'private data')
    failure = %r{Error en \[1/1\] locales.rb \(ArgumentError\). Carga interrumpida\.\n\z}
    expect do
      described_class.run(%w[locales])
    end.to raise_error(ArgumentError, 'private data').and output(failure).to_stdout
  end
end
