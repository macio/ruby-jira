# frozen_string_literal: true

RSpec.describe Jira::Request::Authenticator do
  subject(:authenticator) { described_class.new(request: request) }

  let(:request) { Jira::Request.new }
  let(:token_endpoint) { Jira::Configuration::DEFAULT_OAUTH_TOKEN_ENDPOINT }
  let(:json_headers) { { "Accept" => "application/json", "Content-Type" => "application/json" } }

  before do
    request.auth_type = :basic
    request.email = "user@example.com"
    request.api_token = "token"
    request.cloud_id = "cloud-1"
  end

  describe "#authorization_header" do
    it "builds the basic auth header" do
      expect(authenticator.authorization_header).to eq("Authorization" => "Basic dXNlckBleGFtcGxlLmNvbTp0b2tlbg==")
    end

    it "builds the oauth2 bearer header from an access token" do
      request.auth_type = :oauth2
      request.oauth_access_token = "oauth-token"

      expect(authenticator.authorization_header).to eq("Authorization" => "Bearer oauth-token")
    end

    context "when refreshing the oauth token with the refresh_token grant" do
      before do
        request.auth_type = :oauth2
        request.oauth_client_id = "client-id"
        request.oauth_client_secret = "client-secret"
        request.oauth_refresh_token = "refresh-token"
        request.oauth_grant_type = "refresh_token"

        stub_request(:post, token_endpoint)
          .with(
            body:    {
              grant_type:    "refresh_token",
              client_id:     "client-id",
              client_secret: "client-secret",
              refresh_token: "refresh-token"
            }.to_json,
            headers: json_headers
          )
          .to_return(
            status: 200,
            body:   {
              access_token: "refreshed-token", expires_in: 3600, refresh_token: "rotated-refresh-token"
            }.to_json
          )
      end

      it "returns the bearer header with the refreshed token", :aggregate_failures do
        expect(authenticator.authorization_header).to eq("Authorization" => "Bearer refreshed-token")
        expect(request.oauth_access_token).to eq("refreshed-token")
        expect(request.oauth_refresh_token).to eq("rotated-refresh-token")
        expect(request.oauth_access_token_expires_at).to be > Time.now
      end
    end

    context "when getting the oauth token with the client_credentials grant" do
      before do
        request.auth_type = :oauth2
        request.oauth_client_id = "client-id"
        request.oauth_client_secret = "client-secret"
        request.oauth_grant_type = "client_credentials"

        stub_request(:post, token_endpoint)
          .with(
            body:    {
              grant_type: "client_credentials", client_id: "client-id", client_secret: "client-secret"
            }.to_json,
            headers: json_headers
          )
          .to_return(status: 200, body: { access_token: "service-token", expires_in: 3600 }.to_json)
      end

      it "returns the bearer header with the service token", :aggregate_failures do
        expect(authenticator.authorization_header).to eq("Authorization" => "Bearer service-token")
        expect(request.oauth_access_token).to eq("service-token")
        expect(request.oauth_refresh_token).to be_nil
        expect(request.oauth_access_token_expires_at).to be > Time.now
      end
    end
  end
end
