require 'axe-capybara'
require 'axe-rspec'
require 'pundit/matchers'
require 'view_component/test_helpers'
require 'capybara/rspec'

RSpec.configure do |config|
  config.include Pundit::Matchers, type: :policy
  config.include ViewComponent::TestHelpers, type: :component
  config.include Capybara::RSpecMatchers, type: :component
end
