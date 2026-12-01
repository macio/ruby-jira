# frozen_string_literal: true

# Fixture loading, authorization and WebMock helpers shared by the client specs.
module JiraRequestHelpers
  API_PATHS = { "" => "/rest/api/3", "agile_" => "/rest/agile/1.0" }.freeze
  HTTP_METHODS = %i[get post put delete patch].freeze

  def load_fixture(name)
    fixture_name, extension = name.split(".", 2)
    File.new(File.expand_path("../../fixtures/#{fixture_name}.#{extension || "json"}", __dir__), "r:UTF-8")
  end

  def fixture_json(name)
    JSON.parse(load_fixture(name).read)
  end

  def basic_authorization_value(email = Jira.email, api_token = Jira.api_token)
    credentials = ["#{email}:#{api_token}"].pack("m0")
    "Basic #{credentials}"
  end

  def jira_headers
    {
      "Accept" => "application/json",
      "Authorization" => basic_authorization_value,
      "Content-Type" => "application/json"
    }
  end

  API_PATHS.each do |prefix, api_path|
    HTTP_METHODS.each do |http_method|
      define_method("stub_#{prefix}#{http_method}") do |path, fixture, status_code: 200|
        stub_request(http_method, "#{Jira.endpoint}#{api_path}#{path}")
          .with(headers: jira_headers)
          .to_return(body: load_fixture(fixture), status: status_code)
      end

      define_method("a_#{prefix}#{http_method}") do |path|
        a_request(http_method, "#{Jira.endpoint}#{api_path}#{path}").with(headers: jira_headers)
      end
    end
  end
end
