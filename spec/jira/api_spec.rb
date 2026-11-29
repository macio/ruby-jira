# frozen_string_literal: true

require "spec_helper"

RSpec.describe Jira::API do
  def api(user_agent: nil)
    options = { endpoint: "https://jira.atlassian.net", auth_type: :basic, email: "user@example.com", api_token: "secret" }
    options[:user_agent] = user_agent if user_agent
    described_class.new(options)
  end

  let(:url) { "https://jira.atlassian.net/rest/api/3/myself" }

  before { stub_request(:get, url).to_return(body: "{}") }

  describe "User-Agent header" do
    it "sends the default User-Agent" do
      api.get("/myself")

      expect(a_request(:get, url).with(headers: { "User-Agent" => Jira::Configuration::DEFAULT_USER_AGENT }))
        .to have_been_made
    end

    it "sends each client's own User-Agent, even after another client was created", :aggregate_failures do
      first = api(user_agent: "first-app")
      api(user_agent: "second-app")

      first.get("/myself")

      expect(a_request(:get, url).with(headers: { "User-Agent" => "first-app" })).to have_been_made
      expect(a_request(:get, url).with(headers: { "User-Agent" => "second-app" })).not_to have_been_made
    end
  end
end
