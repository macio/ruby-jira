# frozen_string_literal: true

require "spec_helper"
require "logger"
require "stringio"

RSpec.describe Jira::Request do
  subject(:request) { described_class.new }

  before do
    request.endpoint = "https://jira.atlassian.net"
    request.auth_type = :basic
    request.email = "user@example.com"
    request.api_token = "token"
    request.oauth_client_id = nil
    request.oauth_client_secret = nil
    request.oauth_refresh_token = nil
    request.oauth_grant_type = nil
    request.oauth_token_endpoint = Jira::Configuration::DEFAULT_OAUTH_TOKEN_ENDPOINT
    request.ratelimit_retries = 3
    request.ratelimit_base_delay = 1.0
    request.ratelimit_max_delay = 10.0
  end

  describe ".default_options" do
    it "has expected defaults" do
      default_options = described_class.default_options

      expect(default_options[:format]).to eq(:json)
      expect(default_options[:headers]).to eq(
        "Accept" => "application/json",
        "Content-Type" => "application/json"
      )
      expect(default_options[:parser]).to be_a(Proc)
    end
  end

  describe ".parse" do
    it "returns hash for object response" do
      body = JSON.generate(a: 1, b: 2)

      expect(described_class.parse(body)).to be_a(Jira::ObjectifiedHash)
      expect(described_class.parse(body)[:a]).to eq(1)
    end

    it "returns paginated response for offset payload" do
      body = JSON.generate(isLast: true, total: 1, values: [])

      expect(described_class.parse(body)).to be_a(Jira::PaginatedResponse)
    end

    it "returns nil for an empty body", :aggregate_failures do
      expect(described_class.parse("")).to be_nil
      expect(described_class.parse(nil)).to be_nil
    end
  end

  describe "#request_defaults" do
    it "raises when endpoint is missing" do
      request.endpoint = nil

      expect do
        request.request_defaults
      end.to raise_error(Jira::Error::MissingCredentials, "Please set an endpoint to API")
    end

    it "raises for unsupported auth type" do
      request.auth_type = :token

      expect { request.request_defaults }
        .to raise_error(Jira::Error::MissingCredentials, "Unsupported auth_type 'token'. Use :basic or :oauth2")
    end

    it "raises when basic email is missing" do
      request.email = nil

      expect { request.request_defaults }
        .to raise_error(Jira::Error::MissingCredentials, "Please provide email for :basic auth")
    end

    it "raises when oauth2 token is missing" do
      request.auth_type = :oauth2
      request.oauth_access_token = nil
      request.cloud_id = "cloud-1"

      expect { request.request_defaults }
        .to raise_error(
          Jira::Error::MissingCredentials,
          Jira::Request::OAUTH_MISSING_CREDENTIALS_MESSAGE
        )
    end
  end

  describe "HTTP request methods" do
    it "builds basic URL from endpoint" do
      path = "https://jira.atlassian.net/rest/api/3/project/TEST"
      stub_request(:get, path).to_return(status: 200, body: "{}")

      request.get("/project/TEST")

      expect(
        a_request(:get, path).with(
          headers: {
            "Authorization" => "Basic dXNlckBleGFtcGxlLmNvbTp0b2tlbg=="
          }.merge(described_class.headers)
        )
      ).to have_been_made
    end

    it "builds oauth2 URL with cloud_id" do
      request.auth_type = :oauth2
      request.oauth_access_token = "oauth-token"
      request.cloud_id = "cloud-1"
      path = "https://api.atlassian.com/ex/jira/cloud-1/rest/api/3/project/TEST"
      stub_request(:get, path).to_return(status: 200, body: "{}")

      request.get("/project/TEST")

      expect(
        a_request(:get, path).with(
          headers: {
            "Authorization" => "Bearer oauth-token"
          }.merge(described_class.headers)
        )
      ).to have_been_made
    end

    it "serializes hash body to json" do
      path = "https://jira.atlassian.net/rest/api/3/issue"
      payload = { fields: { summary: "New issue" } }

      stub_request(:post, path).to_return(status: 200, body: "{}")
      request.post("/issue", body: payload)

      expect(a_request(:post, path).with(body: payload.to_json)).to have_been_made
    end
  end

  describe "pagination fetchers" do
    let(:search_path) { "https://jira.atlassian.net/rest/api/3/search" }
    let(:search_jql_path) { "https://jira.atlassian.net/rest/api/3/search/jql" }
    let(:offset_first_page) do
      { startAt: 0, maxResults: 1, total: 2, issues: [{ id: "10001", key: "ED-1", fields: {} }] }
    end
    let(:offset_second_page) do
      { startAt: 1, maxResults: 1, total: 2, issues: [{ id: "10002", key: "ED-2", fields: {} }] }
    end
    let(:cursor_first_page) { { nextPageToken: "token-123", isLast: false, issues: [{ id: "10001" }] } }
    let(:cursor_second_page) { { isLast: true, issues: [{ id: "10002" }] } }

    it "continues offset pagination for POST by injecting startAt into body", :aggregate_failures do
      stub_request(:post, search_path)
        .with { |request_body| JSON.parse(request_body.body).fetch("startAt", nil).nil? }
        .to_return(status: 200, body: JSON.generate(offset_first_page))
      stub_request(:post, search_path)
        .with { |request_body| JSON.parse(request_body.body).fetch("startAt", nil) == 1 }
        .to_return(status: 200, body: JSON.generate(offset_second_page))

      result = request.post("/search", body: { jql: "project = EX", maxResults: 1 })
      all = result.auto_paginate

      expect(all.map { |issue| issue[:key] }).to eq(%w[ED-1 ED-2])
      expect(a_request(:post, search_path)).to have_been_made.twice
    end

    it "continues cursor pagination for POST by injecting nextPageToken into body", :aggregate_failures do
      stub_request(:post, search_jql_path)
        .with { |request_body| JSON.parse(request_body.body).fetch("nextPageToken", nil).nil? }
        .to_return(status: 200, body: JSON.generate(cursor_first_page))
      stub_request(:post, search_jql_path)
        .with { |request_body| JSON.parse(request_body.body).fetch("nextPageToken", nil) == "token-123" }
        .to_return(status: 200, body: JSON.generate(cursor_second_page))

      result = request.post("/search/jql", body: { jql: "project = EX" })
      all = result.auto_paginate

      expect(all.map { |issue| issue[:id] }).to eq(%w[10001 10002])
      expect(a_request(:post, search_jql_path)).to have_been_made.twice
    end
  end

  describe "rate limiting" do
    let(:path) { "https://jira.atlassian.net/rest/api/3/project/TEST" }
    let(:post_path) { "https://jira.atlassian.net/rest/api/3/issue" }

    before do
      request.ratelimit_retries = 2
      allow(Kernel).to receive(:sleep)
    end

    it "retries idempotent requests on 429, sleeping for the Retry-After seconds", :aggregate_failures do
      stub_request(:get, path).to_return(status: 429, headers: { "Retry-After" => "5" })

      expect { request.get("/project/TEST") }.to raise_error(Jira::Error::TooManyRequests)
      expect(a_request(:get, path)).to have_been_made.times(3)
      expect(Kernel).to have_received(:sleep).with(5.0).twice
    end

    it "retries on 429 and sleeps until the X-RateLimit-Reset ISO 8601 timestamp", :aggregate_failures do
      reset_time = (Time.now + 10).iso8601
      stub_request(:get, path).to_return(status: 429, headers: { "X-RateLimit-Reset" => reset_time })

      expect { request.get("/project/TEST") }.to raise_error(Jira::Error::TooManyRequests)
      expect(a_request(:get, path)).to have_been_made.times(3)
      expect(Kernel).to have_received(:sleep).with(be_between(8.0, 10.0)).twice
    end

    it "retries on 503 with X-RateLimit-Reset as integer seconds", :aggregate_failures do
      stub_request(:get, path).to_return(status: 503, headers: { "X-RateLimit-Reset" => "3" }, body: "{}")

      expect { request.get("/project/TEST") }.to raise_error(Jira::Error::ServiceUnavailable)
      expect(a_request(:get, path)).to have_been_made.times(3)
      expect(Kernel).to have_received(:sleep).with(3.0).twice
    end

    it "does not retry non-idempotent requests on 429", :aggregate_failures do
      stub_request(:post, post_path).to_return(status: 429, body: "{}")

      expect { request.post("/issue", body: { fields: { summary: "A" } }) }.to raise_error(Jira::Error::TooManyRequests)
      expect(a_request(:post, post_path)).to have_been_made.once
      expect(Kernel).not_to have_received(:sleep)
    end

    it "does not retry 503 without rate-limit headers", :aggregate_failures do
      stub_request(:get, path).to_return(status: 503, body: "{}")

      expect { request.get("/project/TEST") }.to raise_error(Jira::Error::ServiceUnavailable)
      expect(a_request(:get, path)).to have_been_made.once
      expect(Kernel).not_to have_received(:sleep)
    end

    it "backs off exponentially, with jitter, when no header says how long to wait", :aggregate_failures do
      request.ratelimit_base_delay = 1.0
      stub_request(:get, path).to_return(status: 429, body: "{}")

      expect { request.get("/project/TEST") }.to raise_error(Jira::Error::TooManyRequests)
      expect(Kernel).to have_received(:sleep).with(be_between(0.7, 1.3)).once
      expect(Kernel).to have_received(:sleep).with(be_between(1.4, 2.6)).once
    end

    it "starts the backoff from the base delay when a request allows more retries than configured",
      :aggregate_failures do
      request.ratelimit_base_delay = 1.0
      stub_request(:get, path).to_return(status: 429, body: "{}")

      expect { request.get("/project/TEST", ratelimit_retries: 3) }.to raise_error(Jira::Error::TooManyRequests)
      expect(a_request(:get, path)).to have_been_made.times(4)
      expect(Kernel).to have_received(:sleep).with(be_between(0.7, 1.3)).ordered
      expect(Kernel).to have_received(:sleep).with(be_between(1.4, 2.6)).ordered
      expect(Kernel).to have_received(:sleep).with(be_between(2.8, 5.2)).ordered
    end

    it "starts the backoff from the base delay when a request allows fewer retries than configured" do
      request.ratelimit_base_delay = 1.0
      stub_request(:get, path).to_return(status: 429, body: "{}")

      expect { request.get("/project/TEST", ratelimit_retries: 1) }.to raise_error(Jira::Error::TooManyRequests)
      expect(Kernel).to have_received(:sleep).with(be_between(0.7, 1.3)).once
    end

    it "makes ratelimit_retries + 1 requests in total and sleeps once per retry", :aggregate_failures do
      stub_request(:get, path).to_return(status: 429, headers: { "Retry-After" => "1" }, body: "{}")

      expect { request.get("/project/TEST") }.to raise_error(Jira::Error::TooManyRequests)
      expect(a_request(:get, path)).to have_been_made.times(3)
      expect(Kernel).to have_received(:sleep).with(1.0).twice
    end

    it "lets a request override the retry count" do
      stub_request(:get, path).to_return(status: 429, headers: { "Retry-After" => "1" }, body: "{}")

      expect { request.get("/project/TEST", ratelimit_retries: 0) }.to raise_error(Jira::Error::TooManyRequests)
      expect(a_request(:get, path)).to have_been_made.once
    end
  end

  it_behaves_like "a loggable" do
    let(:loggable) { request }
  end

  describe "request logging" do
    let(:log) { StringIO.new }

    before do
      Jira.logger = Logger.new(log)
      stub_request(:post, "https://jira.atlassian.net/rest/api/3/issue?notifyUsers=false").to_return(body: "{}")
    end

    it "logs the method, path and query but not the body", :aggregate_failures do
      request.post("/issue", query: { notifyUsers: false }, body: { fields: { summary: "Secret summary" } })

      expect(log.string).to include("POST /issue")
      expect(log.string).to include("notifyUsers")
      expect(log.string).not_to include("Secret summary")
    end
  end
end
