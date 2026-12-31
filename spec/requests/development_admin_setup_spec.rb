require 'rails_helper'
require_relative '../../db/development_admin_setup'

RSpec.describe DevelopmentAdminSetup, type: :request do
  let(:directory) { Dir.mktmpdir }
  let(:path) { Pathname(directory).join('.env.development') }

  around do |example|
    previous = ENV.fetch(DevelopmentSuperAdmin::KEY, nil)
    example.run
  ensure
    FileUtils.remove_entry_secure(directory)
    ENV[DevelopmentSuperAdmin::KEY] = previous
  end

  it 'refuses to create credentials outside development' do
    expect { described_class.run(path) }.to raise_error(RuntimeError, /Solo se permite/)
    expect(path).not_to exist
  end

  it 'preserves local entries and validates login and logout without disclosing the password', :aggregate_failures do
    allow(DevelopmentSuperAdmin).to receive(:ensure_development!)
    path.write('EXISTING=ok')
    expect { described_class.run(path) }.to output(/Acceso verificado/).to_stdout
    password = Dotenv.parse(path.to_s).fetch(DevelopmentSuperAdmin::KEY)
    expect(password.length).to be >= 32
    expect(path.stat.mode & 0o777).to eq(0o600)
    expect(path.read).to start_with("EXISTING=ok\n")
    expect { described_class.run(path) }.not_to output(/#{Regexp.escape(password)}/).to_stdout
    expect(Session.live).to be_empty
  end
end
