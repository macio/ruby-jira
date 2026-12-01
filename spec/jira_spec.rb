# frozen_string_literal: true

RSpec.describe Jira do
  it "has a version number" do
    expect(Jira::VERSION).not_to be_nil
  end

  describe ".actions" do
    subject(:actions) { described_class.actions }

    it "lists the methods of every API module, including those whose name contains an HTTP verb" do
      expect(actions).to include(:myself, :search_issues_jql_post, :board_epic_issues)
    end

    it "leaves out configuration accessors and HTTP helpers" do
      expect(actions).to(be_none { |name| %i[endpoint= email api_token get post agile_get url_encode].include?(name) })
    end
  end

  describe ".respond_to?" do
    it "answers without a configured endpoint", :aggregate_failures do
      described_class.endpoint = nil

      expect(described_class.respond_to?(:myself)).to be(true)
      expect(described_class.respond_to?(:no_such_method)).to be(false)
    end
  end

  describe "module-level calls" do
    let(:token_endpoint) { Jira::Configuration::DEFAULT_OAUTH_TOKEN_ENDPOINT }

    before do
      described_class.configure do |config|
        config.auth_type = :oauth2
        config.oauth_access_token = nil
        config.oauth_client_id = "client-id"
        config.oauth_client_secret = "client-secret"
        config.oauth_refresh_token = "refresh-1"
        config.oauth_grant_type = "refresh_token"
        config.cloud_id = "cloud-1"
      end
      stub_request(:post, token_endpoint)
        .to_return(body: { access_token: "token-1", refresh_token: "refresh-2", expires_in: 3600 }.to_json)
      stub_request(:get, %r{/ex/jira/cloud-\d/rest/api/3/myself}).to_return(body: "{}")
    end

    it "reuse one client, so the OAuth token is fetched once" do
      3.times { described_class.myself }

      expect(a_request(:post, token_endpoint)).to have_been_made.once
    end

    it "write rotated OAuth tokens back to the configuration", :aggregate_failures do
      described_class.myself

      expect(described_class.oauth_access_token).to eq("token-1")
      expect(described_class.oauth_refresh_token).to eq("refresh-2")
      expect(described_class.oauth_access_token_expires_at).to be > Time.now
    end

    it "use a new client after the configuration changes, keeping the refreshed token", :aggregate_failures do
      described_class.myself
      described_class.cloud_id = "cloud-2"
      described_class.myself

      expect(a_request(:get, %r{/ex/jira/cloud-2/rest/api/3/myself})).to have_been_made
      expect(a_request(:post, token_endpoint)).to have_been_made.once
    end
  end
end
