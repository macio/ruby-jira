# frozen_string_literal: true

require "simplecov"

SimpleCov.start

require "jira"
require "webmock/rspec"

WebMock.disable_net_connect!(allow_localhost: true)

Dir[File.join(__dir__, "support/{helpers,shared_examples}/**/*.rb")].each { |file| require file }

RSpec.configure do |config|
  config.include JiraRequestHelpers
  config.example_status_persistence_file_path = ".rspec_status"
  config.disable_monkey_patching!
  config.order = :random
  Kernel.srand config.seed

  config.expect_with :rspec do |expectations|
    expectations.syntax = :expect
  end

  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end

  config.before do |example|
    next if example.metadata[:live]

    Jira.reset
    Jira.endpoint = "https://jira.atlassian.net"
    Jira.auth_type = :basic
    Jira.email = "user@example.com"
    Jira.api_token = "secret"
    Jira.oauth_access_token = nil
    Jira.cloud_id = nil
  end
end
