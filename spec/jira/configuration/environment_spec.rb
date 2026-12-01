# frozen_string_literal: true

RSpec.describe Jira::Configuration::Environment do
  subject(:options) { described_class.new(env).to_h }

  let(:env) { {} }

  context "when no variable is set" do
    it "uses the defaults", :aggregate_failures do
      expect(options).to include(
        endpoint:             nil,
        auth_type:            :basic,
        oauth_token_endpoint: Jira::Configuration::DEFAULT_OAUTH_TOKEN_ENDPOINT,
        ratelimit_retries:    Jira::Configuration::DEFAULT_RATELIMIT_RETRIES,
        ratelimit_base_delay: Jira::Configuration::DEFAULT_RATELIMIT_BASE_DELAY,
        ratelimit_max_delay:  Jira::Configuration::DEFAULT_RATELIMIT_MAX_DELAY,
        httparty:             nil,
        user_agent:           Jira::Configuration::DEFAULT_USER_AGENT,
        logger:               nil
      )
    end

    it "returns every option except the runtime-only token expiry" do
      expect(options.keys).to match_array(Jira::Configuration::VALID_OPTIONS_KEYS - [:oauth_access_token_expires_at])
    end
  end

  context "when credentials are set" do
    let(:env) do
      {
        "JIRA_ENDPOINT" => "https://example.atlassian.net",
        "JIRA_EMAIL" => "me@example.com",
        "JIRA_API_TOKEN" => "token",
        "JIRA_OAUTH_CLIENT_ID" => "client-id",
        "JIRA_CLOUD_ID" => "cloud-1",
        "JIRA_AUTH_TYPE" => "oauth2"
      }
    end

    it "reads them", :aggregate_failures do
      expect(options).to include(
        endpoint:        "https://example.atlassian.net",
        email:           "me@example.com",
        api_token:       "token",
        oauth_client_id: "client-id",
        cloud_id:        "cloud-1",
        auth_type:       :oauth2
      )
    end
  end

  context "when rate limit variables are set" do
    let(:env) do
      { "JIRA_RATELIMIT_RETRIES" => "7", "JIRA_RATELIMIT_BASE_DELAY" => "0.5", "JIRA_RATELIMIT_MAX_DELAY" => "12" }
    end

    it "parses them", :aggregate_failures do
      expect(options).to include(ratelimit_retries: 7, ratelimit_base_delay: 0.5, ratelimit_max_delay: 12.0)
    end
  end

  context "when a rate limit variable is empty" do
    let(:env) { { "JIRA_RATELIMIT_RETRIES" => "" } }

    it "uses the default" do
      expect(options[:ratelimit_retries]).to eq(Jira::Configuration::DEFAULT_RATELIMIT_RETRIES)
    end
  end

  context "when a rate limit variable is malformed" do
    it "names the integer variable" do
      env["JIRA_RATELIMIT_RETRIES"] = "abc"

      expect { options }.to raise_error(Jira::Error::InvalidConfiguration, /JIRA_RATELIMIT_RETRIES must be an integer/)
    end

    it "names the float variable" do
      env["JIRA_RATELIMIT_BASE_DELAY"] = "soon"

      expect { options }.to raise_error(Jira::Error::InvalidConfiguration, /JIRA_RATELIMIT_BASE_DELAY must be a number/)
    end
  end

  context "when JIRA_HTTPARTY_OPTIONS is a YAML mapping" do
    let(:env) { { "JIRA_HTTPARTY_OPTIONS" => "timeout: 5\nheaders:\n  X-Test: yes\n" } }

    it "symbolizes the keys, including nested ones" do
      expect(options[:httparty]).to eq(timeout: 5, headers: { "X-Test": true })
    end
  end

  context "when JIRA_HTTPARTY_OPTIONS is not a mapping" do
    let(:env) { { "JIRA_HTTPARTY_OPTIONS" => "- one\n- two\n" } }

    it "raises" do
      expect { options }.to raise_error(Jira::Error::InvalidConfiguration, /must be a YAML mapping/)
    end
  end

  context "when JIRA_HTTPARTY_OPTIONS is invalid YAML" do
    let(:env) { { "JIRA_HTTPARTY_OPTIONS" => "a: [1, 2" } }

    it "raises" do
      expect { options }.to raise_error(Jira::Error::InvalidConfiguration, /not valid YAML/)
    end
  end

  context "when JIRA_HTTPARTY_OPTIONS tries to instantiate arbitrary classes" do
    let(:env) { { "JIRA_HTTPARTY_OPTIONS" => "value: !ruby/object:Object {}\n" } }

    it "refuses them" do
      expect { options }.to raise_error(Jira::Error::InvalidConfiguration, /not valid YAML/)
    end
  end
end
