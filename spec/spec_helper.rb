ENV['RAILS_ENV'] ||= 'test'
abort 'Run specs in the test environment only' unless ENV['RAILS_ENV'] == 'test'

require 'simplecov'
SimpleCov.start 'rails'

require 'timecop'

RSpec.configure do |config|
  config.order = :random
  config.after { Timecop.return }
  config.before(:suite) { srand config.seed }
end
