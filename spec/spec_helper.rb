ENV['RAILS_ENV'] ||= 'test'
abort 'Run specs in the test environment only' unless ENV['RAILS_ENV'] == 'test'

require 'simplecov'
SimpleCov.start 'rails' do
  enable_coverage :branch
  if ENV['CI'] == 'true'
    coverage :line do
      minimum 90
      minimum 80, per: :file
      minimum 100, per: %r{app/(policies/|controllers/application_controller)}
      minimum 100, per: %r{lib/(database_role|deployment_security|request_limits|request_log)\.rb$}
      maximum_drop 0
    end
    coverage :branch, minimum: 80
  end
end

require 'timecop'

RSpec.configure do |config|
  config.order = :random
  config.after { Timecop.return }
  config.before(:suite) { srand config.seed }
end
