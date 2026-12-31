require 'spec_helper'
require_relative '../config/environment'
abort 'Expected Rails test environment' unless Rails.env.test?

require 'rspec/rails'
require 'database_cleaner/active_record'
require 'shoulda/matchers'

database = ActiveRecord::Base.connection_db_config
unless database.adapter == 'postgresql' && database.database.to_s.end_with?('_test')
  abort 'Expected a PostgreSQL test database ending in _test'
end

require_relative 'support/quality'

ActiveRecord::Migration.maintain_test_schema! unless RSpec.configuration.dry_run?

Shoulda::Matchers.configure do |config|
  config.integrate do |with|
    with.test_framework :rspec
    with.library :rails
  end
end

RSpec.configure do |config|
  config.infer_spec_type_from_file_location!
  config.include FactoryBot::Syntax::Methods
  config.use_transactional_fixtures = false
  config.before(:suite) { Faker::Config.random = Random.new(config.seed) }

  config.around do |example|
    cleaner = DatabaseCleaner[:active_record]
    external = example.metadata[:js] || example.metadata[:multiple_connections]
    cleaner.strategy = external ? :deletion : :transaction
    cleaner.cleaning { example.run }
  end

  # Capybara 3.40 resets storage with a wildcard origin rejected by recent Chrome.
  # A fresh driver isolates cookies and storage while preserving Rails server errors.
  config.after(:each, :js, type: :system) { Capybara.current_session.driver.quit }

  config.before(:each, type: :system) do |example|
    if example.metadata[:js]
      driven_by :selenium, using: :headless_chrome do |options|
        options.add_argument('--no-sandbox') if Process.uid.zero?
      end
    else
      driven_by :rack_test
    end
  end
end
